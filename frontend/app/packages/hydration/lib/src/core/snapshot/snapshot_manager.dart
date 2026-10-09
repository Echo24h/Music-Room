import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fixnum/fixnum.dart';
import 'package:flutter/foundation.dart';
import 'package:chihuahua/chihuahua.dart';

import '../../annotations/hydration_annotation.dart';
import '../../adapters/chihuahua_patch_adapter.dart';
import '../../contracts/_contracts.dart';
import '../../models/hydration.models.dart';
import '../assets/asset_orphan_cleaner.dart';

/// Manages baseline snapshot installation, queue checkpoints, and server-side
/// catchup fallbacks when Chihuahua event streams are truncated or expired.
///
/// Ensures local SQLite storage converges with server state across all registered tables.
class HydrationSnapshotManager implements IHydrationSnapshotManager {
  final IHydrationDatabase db;
  final ChihuahuaClient chihuahuaClient;
  final PatchApiClient? patchClient;
  final Directory? snapshotStorageDir;
  final HydrationLogger logger;
  IAssetDownloadCoordinator? assetCoordinator;
  AssetOrphanCleaner? orphanCleaner;

  int? _installedSnapshotVersion;
  Int64 _latestKnownSequence = Int64.ZERO;

  /// The highest sequence watermark observed from server responses or patches.
  @visibleForTesting
  Int64 get latestKnownSequence => _latestKnownSequence;

  HydrationSnapshotManager({
    required this.db,
    required this.chihuahuaClient,
    this.patchClient,
    this.snapshotStorageDir,
    this.assetCoordinator,
    this.orphanCleaner,
    HydrationLogger? logger,
  }) : logger = logger ?? HydrationLogger.shared;

  // ===========================================================================
  // BASELINE SNAPSHOT INSTALLATION
  // ===========================================================================

  /// Returns the version number of the currently applied baseline snapshot archive, if any.
  @override
  Future<int?> getInstalledSnapshotVersion() async {
    return _installedSnapshotVersion;
  }

  /// Installs a baseline snapshot archive from [archivePath] into SQLite.
  ///
  /// Parses the archive JSON across all registered tables, performs batch upserts,
  /// updates [_installedSnapshotVersion], and runs an orphan cleanup pass.
  @override
  Future<void> installBaselineSnapshot({
    required int snapshotVersion,
    required String archivePath,
  }) async {
    _logInstallingBaseline(snapshotVersion, archivePath);

    // Step 1: Read and parse archive JSON file if it exists
    final file = File(archivePath);
    if (await file.exists()) {
      await _parseBaselineArchiveFile(file);
    }

    // Step 2: Record installed snapshot version checkpoint
    _installedSnapshotVersion = snapshotVersion;

    // Step 3: Trigger orphan cleaner pass to purge unreferenced legacy assets
    if (orphanCleaner != null) {
      await orphanCleaner!.cleanOrphans();
    }

    _logBaselineInstalled(snapshotVersion);
  }

  // ===========================================================================
  // QUEUE CHECKPOINTING & RECOVERY
  // ===========================================================================

  /// Persists a diagnostic checkpoint log of pending and in-progress hydration tasks.
  @override
  Future<void> persistInFlightState() async {
    // Step 1: Query tasks currently pending or processing
    final pending = await db.fetchInFlightQueueTasks();

    _logPersistedCheckpoint(pending.length);
  }

  /// Resets interrupted in-flight tasks in `hydration_queue` back to pending.
  ///
  /// Invoked during cold starts to safely resume tasks interrupted by unexpected process exit.
  @override
  Future<void> recoverInterruptedTasks() async {
    // Step 1: Use centralized method to transition inProgress tasks back to pending
    final updated = await db.resetInterruptedQueueTasks();

    _logRecoveredInterruptedTasks(updated);
  }

  // ===========================================================================
  // CATCHUP SNAPSHOT FALLBACK PIPELINE
  // ===========================================================================

  /// Handles server-side snapshot fallback signaled through Chihuahua's catchup channel.
  ///
  /// Conforms to [ChihuahuaSnapshotHydrationHandler].
  /// Operates completely dynamically against any registered table without hardcoded schemas.
  Future<Int64> handleServerSnapshotFallback({
    required List<String> aggregateIds,
    required bool isFullReset,
    String? table,
    IAssetDownloadCoordinator? coordinatorOverride,
  }) async {
    _logCatchupFallbackTriggered(
      isFullReset: isFullReset,
      aggregateIds: aggregateIds,
      table: table,
    );

    // Initialize sequence watermark from the latest known sequence (or ZERO on cold start)
    Int64 latestSequence = _latestKnownSequence;

    try {
      // Step 1: Determine target tables to process (specific table or all registered tables)
      final tablesToProcess = table != null
          ? [table]
          : db.getAllRegisteredTables();

      final effectiveClient = patchClient ??
          ChihuahuaPatchAdapter(chihuahuaClient: chihuahuaClient);
      final effectiveCoordinator = coordinatorOverride ?? assetCoordinator;

      for (final currentTable in tablesToProcess) {
        final tableFields = db.getTableFields(currentTable);
        if (tableFields.isEmpty) continue;

        // Step 2: Resolve concrete record IDs that need hydration on this table
        final idsToHydrate = await _resolveTargetIds(
          currentTable: currentTable,
          aggregateIds: aggregateIds,
          isFullReset: isFullReset,
          tableCount: tablesToProcess.length,
        );
        if (idsToHydrate.isEmpty) continue;

        // Step 3: Fetch remote sparse patch payloads for target IDs
        final patches = await effectiveClient.fetchPatch(
          table: currentTable,
          ids: idsToHydrate,
          fieldMask: tableFields.map((f) => f.columnName).toSet(),
        );

        // Step 4: Process and persist each patch record
        for (final rawPatch in patches) {
          final envelope = PatchEnvelope.fromMap(rawPatch);
          final id = envelope.idOrNull;
          if (id == null) continue;

          // Track latest sequence ID for stream checkpoint resumption.
          // Server state mutations attribute sequence IDs, whereas read-only HTTP fetches may omit them.
          final seq = envelope.sequenceId;
          if (seq != null && seq > latestSequence) {
            latestSequence = seq;
          }

          // Check for authoritative server deletion tombstone (strictly is_deleted == true)
          if (envelope.isDeleted) {
            await db.purgeHydrationTasks(currentTable, id);
            await db.deleteRecord(currentTable, id);
            continue;
          }

          // Hydrate heavy assets if a coordinator is active
          if (effectiveCoordinator != null) {
            await _hydrateSnapshotAssets(
              coordinator: effectiveCoordinator,
              table: currentTable,
              recordId: id,
              tableFields: tableFields,
              envelope: envelope,
            );
          }

          // Persist sparse record updates to SQLite
          await _persistSnapshotPatch(
            table: currentTable,
            recordId: id,
            tableFields: tableFields,
            envelope: envelope,
          );
        }

        _logSnapshotHydrationComplete(currentTable, patches.length);
      }
    } catch (e, st) {
      _logSnapshotHydrationError(e);
      debugPrint('Snapshot hydration error: $e\n$st');
    }

    if (latestSequence > _latestKnownSequence) {
      _latestKnownSequence = latestSequence;
    }

    return latestSequence;
  }

  // ===========================================================================
  // PRIVATE RECOVERY & PERSISTENCE HELPERS
  // ===========================================================================

  /// Reads and parses records from a baseline snapshot JSON archive file.
  Future<void> _parseBaselineArchiveFile(File file) async {
    try {
      final content = await file.readAsString();
      final decoded = jsonDecode(content);
      if (decoded is Map<String, dynamic>) {
        for (final entry in decoded.entries) {
          final table = entry.key;
          final records = entry.value;
          final tableFields = db.getTableFields(table);
          if (records is List && tableFields.isNotEmpty) {
            for (final record in records) {
              if (record is Map<String, dynamic>) {
                final id = record['id'] as String?;
                if (id == null) continue;
                final envelope = PatchEnvelope.fromMap(record);
                final typedPatch = envelope.extractFields(tableFields);
                await db.upsertSparsePatch(
                  id: id,
                  patch: typedPatch,
                  status: HydrationStatus.done,
                );
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Failed to parse baseline archive: $e');
    }
  }

  /// Determines which record IDs in [currentTable] require snapshot hydration.
  Future<List<String>> _resolveTargetIds({
    required String currentTable,
    required List<String> aggregateIds,
    required bool isFullReset,
    required int tableCount,
  }) async {
    if (isFullReset || aggregateIds.isEmpty) {
      // Full baseline reset: hydrate every existing record
      return await db.fetchAllRowIds(
        tableName: currentTable,
      );
    } else {
      // Selective reset: match candidate aggregate IDs against currentTable
      final foundIds = await db.fetchExistingMatchingIds(
        tableName: currentTable,
        candidateIds: aggregateIds,
      );

      if (foundIds.isNotEmpty) {
        return foundIds.toList();
      } else if (tableCount == 1) {
        return aggregateIds;
      }
      return const [];
    }
  }

  /// Downloads and stores binary heavy blob assets referenced by [envelope].
  Future<void> _hydrateSnapshotAssets({
    required IAssetDownloadCoordinator coordinator,
    required String table,
    required String recordId,
    required List<DatabaseField> tableFields,
    required PatchEnvelope envelope,
  }) async {
    for (final field in tableFields) {
      if (field.weight == PayloadWeight.heavyBlob && envelope.hasField(field)) {
        final remoteUrl = envelope.getFieldValue(field);
        if (remoteUrl is String && remoteUrl.isNotEmpty) {
          try {
            await coordinator.hydrateAsset(
              table: table,
              recordId: recordId,
              field: field,
              remoteUrl: remoteUrl,
              subDirectory: HttpHeaderConstants.defaultSubDir,
            );
            _logSnapshotAssetSaved(table, recordId, remoteUrl);
          } catch (err) {
            _logSnapshotAssetError(remoteUrl, err);
          }
        }
      }
    }
  }

  /// Formats and commits incoming patch values to SQLite with [HydrationStatus.done].
  Future<void> _persistSnapshotPatch({
    required String table,
    required String recordId,
    required List<DatabaseField> tableFields,
    required PatchEnvelope envelope,
  }) async {
    final typedPatch = envelope.extractFields(tableFields);

    await db.upsertSparsePatch(
      id: recordId,
      patch: typedPatch,
      status: HydrationStatus.done,
    );
  }

  // ===========================================================================
  // PRIVATE LOGGING HELPERS
  // ===========================================================================

  void _logInstallingBaseline(int snapshotVersion, String archivePath) {
    logger.warning(
      'Snapshot Recovery',
      'Installing baseline snapshot archive (v$snapshotVersion) from "$archivePath"...',
      {'version': snapshotVersion, 'path': archivePath},
    );
  }

  void _logBaselineInstalled(int snapshotVersion) {
    logger.success(
      'Snapshot Recovery',
      'Baseline snapshot v$snapshotVersion successfully installed. All baseline entities marked hydrated.',
      {'version': snapshotVersion},
    );
  }

  void _logPersistedCheckpoint(int pendingCount) {
    logger.info(
      'Snapshot Recovery',
      'Persisted checkpoint of $pendingCount in-flight hydration queue entries.',
      {'count': pendingCount},
    );
  }

  void _logRecoveredInterruptedTasks(int updated) {
    logger.info(
      'Snapshot Recovery',
      'Reset $updated interrupted in-flight hydration tasks back to pending.',
      {'recoveredCount': updated},
    );
  }

  void _logCatchupFallbackTriggered({
    required bool isFullReset,
    required List<String> aggregateIds,
    required String? table,
  }) {
    logger.warning(
      'Snapshot Recovery',
      'Chihuahua Catchup Snapshot Fallback Triggered! Server log truncated/expired. '
      'Mode: ${isFullReset ? "Full Baseline Reset" : "Selective Snapshot (${aggregateIds.length} aggregates)"}',
      {'isFullReset': isFullReset, 'aggregateIds': aggregateIds, 'table': table},
    );
  }

  void _logSnapshotHydrationComplete(String table, int hydratedCount) {
    logger.success(
      'Snapshot Recovery',
      'Snapshot hydration complete for $table! Updated $hydratedCount records in SQLite.',
      {'table': table, 'hydratedCount': hydratedCount},
    );
  }

  void _logSnapshotHydrationError(Object error) {
    logger.error(
      'Snapshot Recovery',
      'Snapshot hydration encountered error: $error',
    );
  }

  void _logSnapshotAssetSaved(String table, String recordId, String remoteUrl) {
    logger.success(
      'Snapshot Recovery',
      'Snapshot asset saved to disk: "$remoteUrl" for $recordId.',
      {'table': table, 'id': recordId, 'url': remoteUrl},
    );
  }

  void _logSnapshotAssetError(String remoteUrl, Object error) {
    logger.warning(
      'Snapshot Recovery',
      'Could not download snapshot asset "$remoteUrl": $error',
    );
  }
}
