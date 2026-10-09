import 'dart:async';
import 'dart:io';

import '../../annotations/hydration_annotation.dart';
import '../../contracts/_contracts.dart';
import '../../models/hydration.models.dart';
import '../assets/asset_lru_pruner.dart';
import '../assets/asset_orphan_cleaner.dart';
import 'hydration_retry_policy.dart';

/// Periodically queries all registered tables for records with pending hydration
/// and fetches columns annotated with [HydrationMode.background].
///
/// Also handles draining tasks recorded in `hydration_queue` with exponential backoff retry.
class HydrationDrainWorker implements IHydrationDrainWorker {
  final IHydrationDatabase db;
  final PatchApiClient client;
  final AssetLruCachePruner? pruner;
  final AssetOrphanCleaner? orphanCleaner;
  final DeletionPredicate? isPendingDeletion;
  final HydrationRetryPolicy retryPolicy;

  Timer? _timer;
  bool _isProcessing = false;
  bool _isCancelled = false;

  HydrationDrainWorker(
    this.db,
    this.client, {
    this.pruner,
    this.orphanCleaner,
    this.isPendingDeletion,
    HydrationRetryPolicy? retryPolicy,
  }) : retryPolicy = retryPolicy ?? HydrationRetryPolicy();

  // ===========================================================================
  // WORKER LIFECYCLE & SCHEDULING
  // ===========================================================================

  /// Indicates whether the drain worker is actively executing a queue pass or table sweep.
  @override
  bool get isRunning => _isProcessing;

  /// Starts the periodic background sweep with the specified [interval].
  void start({Duration interval = const Duration(seconds: 15)}) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => runBackgroundSweep());
  }

  /// Cancels any active timer and halts subsequent background sweeps.
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Cancels the ongoing drain run and halts subsequent work immediately.
  @override
  void cancel() {
    _isCancelled = true;
    stop();
  }

  // ===========================================================================
  // QUEUE DRAIN PIPELINE
  // ===========================================================================

  /// Processes eligible pending tasks from `hydration_queue` and registered table sweeps
  /// bounded by [budget].
  ///
  /// Returns the total number of successfully processed and persisted queue items.
  @override
  Future<int> processPendingQueue({
    HydrationDrainBudget budget = const HydrationDrainBudget(),
  }) async {
    _isProcessing = true;
    _isCancelled = false;

    var processed = 0;
    try {
      // Step 1: Drain eligible tasks registered in hydration_queue
      processed += await _drainQueueBatch(budget);

      // Step 2: Run opportunistic background sweep on registered tables if not cancelled
      if (!_isCancelled) {
        await runBackgroundSweep(batchSize: budget.maxCostPerBatch);
      }
    } finally {
      _isProcessing = false;
    }
    return processed;
  }

  /// Queries and executes eligible pending tasks from `hydration_queue`.
  Future<int> _drainQueueBatch(HydrationDrainBudget budget) async {
    final now = DateTime.now().millisecondsSinceEpoch;

    // Step 1: Fetch tasks that are pending and ready for retry (nextRetryAt <= now or null)
    final queueItems = await db.fetchPendingQueueBatch(
      limit: budget.maxCostPerBatch,
      currentTimestamp: now,
    );

    if (queueItems.isEmpty) return 0;

    // Step 2: Group tasks by target table to consolidate remote RPC batch requests
    final byTable = <String, List<HydrationQueueRecord>>{};
    for (final item in queueItems) {
      byTable.putIfAbsent(item.targetTable, () => []).add(item);
    }

    var processed = 0;
    for (final entry in byTable.entries) {
      if (_isCancelled) break;
      processed += await _processTableBatch(entry.key, entry.value);
    }

    return processed;
  }

  /// Processes a batch of queue items belonging to [targetTable].
  Future<int> _processTableBatch(
    String targetTable,
    List<HydrationQueueRecord> items,
  ) async {
    // Step 1: Partition items, deferring records marked for deletion
    final partition = await _partitionActiveAndDeferred(targetTable, items);

    // Keep deferred items in pending state
    if (partition.deferredItemIds.isNotEmpty) {
      await db.updateQueueStatus(
        itemIds: partition.deferredItemIds,
        status: HydrationStatus.pending,
      );
    }

    if (partition.activeItems.isEmpty) return 0;

    final activeItems = partition.activeItems;
    final ids = activeItems.map((i) => i.recordId).toSet().toList();
    final fields = activeItems.map((i) => i.fieldName).toSet();
    final itemIds = activeItems.map((i) => i.id).toList();

    // Step 2: Transition active items to inProgress to prevent concurrent claims
    await db.updateQueueStatus(
      itemIds: itemIds,
      status: HydrationStatus.inProgress,
    );

    try {
      // Step 3: Fetch remote patch data via API client
      final patches = await client.fetchPatch(
        table: targetTable,
        ids: ids,
        fieldMask: fields,
      );

      // Step 4: Persist patches atomically in a transaction and purge finished queue items
      final tableFields = _resolveTableFields(targetTable);
      await db.transaction(() async {
        for (final rawPatch in patches) {
          final envelope = PatchEnvelope.fromMap(rawPatch);
          final id = envelope.idOrNull;
          if (id == null) continue;

          // Check for authoritative server deletion tombstone (strictly is_deleted == true)
          if (envelope.isDeleted) {
            await db.purgeHydrationTasks(targetTable, id);
            await db.deleteRecord(targetTable, id);
            continue;
          }

          final typedPatch = envelope.extractFields(tableFields);
          await db.upsertSparsePatch(
            id: id,
            patch: typedPatch,
            status: HydrationStatus.done,
          );
        }

        await db.deleteQueueItems(itemIds);
      });

      return activeItems.length;
    } on HttpException catch (e) {
      if (e.message.contains('404') || e.uri?.toString().contains('404') == true) {
        // Authoritative 404: purge deleted records
        await db.transaction(() async {
          for (final id in ids) {
            await db.purgeHydrationTasks(targetTable, id);
            await db.deleteRecord(targetTable, id);
          }
        });
        return activeItems.length;
      }
      await _handleBatchFailure(activeItems, e);
      rethrow;
    } catch (e) {
      await _handleBatchFailure(activeItems, e);
      rethrow;
    }
  }

  // ===========================================================================
  // TABLE BACKGROUND SWEEP
  // ===========================================================================

  /// Iterates through every table registered in database and runs a background hydration sweep.
  Future<void> runBackgroundSweep({int batchSize = 50}) async {
    if (_isProcessing) return;
    _isProcessing = true;

    try {
      for (final tableName in db.getAllRegisteredTables()) {
        await _sweepTable(tableName, batchSize: batchSize);
      }
    } finally {
      _isProcessing = false;
    }
  }

  /// Executes the 4-phase hydration cycle for a single table:
  /// 1. Resolve background fields
  /// 2. Fetch & lock pending records
  /// 3. Request remote patch data
  /// 4. Apply updates & advance status
  Future<void> _sweepTable(String tableName, {required int batchSize}) async {
    // Step 1: Resolve schema fields designated for background hydration
    final backgroundFields = _getBackgroundFields(tableName);
    if (backgroundFields.isEmpty) return;

    // Step 2: Fetch IDs currently in pending hydration status
    final pendingIds = await _fetchPendingIds(tableName, limit: batchSize);
    if (pendingIds.isEmpty) return;

    // Step 3: Transition rows to inProgress to avoid duplicate concurrent sweeps
    await _updateHydrationStatus(tableName, pendingIds, HydrationStatus.inProgress);

    try {
      // Step 4: Request remote sparse patch values
      final fieldMask = backgroundFields.map((f) => f.columnName).toSet();
      final patches = await client.fetchPatch(
        table: tableName,
        ids: pendingIds,
        fieldMask: fieldMask,
      );

      // Step 5: Commit patches to SQLite with done status
      await _applyPatches(
        tableName: tableName,
        patches: patches,
        fields: backgroundFields,
      );
    } catch (_) {
      // Revert status back to failed so subsequent cycles or monitors can detect it
      await _updateHydrationStatus(tableName, pendingIds, HydrationStatus.failed);
      rethrow;
    }
  }

  // ===========================================================================
  // STORAGE MAINTENANCE
  // ===========================================================================

  /// Runs periodic maintenance on local binary assets: LRU pruning and orphan cleanup.
  Future<int> runStorageMaintenance({
    String subDirectory = HttpHeaderConstants.defaultSubDir,
  }) async {
    var reclaimed = 0;
    if (pruner != null) {
      reclaimed += await pruner!.pruneToQuota(subDirectory: subDirectory);
    }
    if (orphanCleaner != null) {
      reclaimed += await orphanCleaner!.cleanOrphans(subDirectory: subDirectory);
    }
    return reclaimed;
  }

  // ===========================================================================
  // PRIVATE PROCESSING & RECOVERY HELPERS
  // ===========================================================================

  /// Partitions [items] into active tasks and those deferred due to pending deletion.
  Future<({List<HydrationQueueRecord> activeItems, List<String> deferredItemIds})>
      _partitionActiveAndDeferred(
    String targetTable,
    List<HydrationQueueRecord> items,
  ) async {
    final activeItems = <HydrationQueueRecord>[];
    final deferredItemIds = <String>[];

    for (final item in items) {
      final isDeleted = isPendingDeletion != null
          ? await isPendingDeletion!(targetTable, item.recordId)
          : await db.isRecordMarkedDeleted(targetTable, item.recordId);
      if (isDeleted) {
        deferredItemIds.add(item.id);
      } else {
        activeItems.add(item);
      }
    }

    return (activeItems: activeItems, deferredItemIds: deferredItemIds);
  }

  /// Handles failure of a queue batch by recording backoff retry or moving to dead-letter (failed).
  Future<void> _handleBatchFailure(
    List<HydrationQueueRecord> items,
    Object error,
  ) async {
    final isTransient = retryPolicy.isTransientError(error);

    for (final item in items) {
      final nextCount = item.retryCount + 1;
      if (isTransient && nextCount < retryPolicy.maxRetries) {
        final nextRetry = retryPolicy.computeNextRetry(nextCount);
        await db.updateQueueItemStatus(
          itemId: item.id,
          status: HydrationStatus.pending,
          retryCount: nextCount,
          nextRetryAt: nextRetry.millisecondsSinceEpoch,
          lastError: error.toString(),
        );
      } else {
        await db.updateQueueItemStatus(
          itemId: item.id,
          status: HydrationStatus.failed,
          retryCount: nextCount,
          nextRetryAt: null,
          lastError: error.toString(),
        );
      }
    }
  }

  /// Returns IDs for rows where `hydration_status` equals 'pending'.
  Future<List<String>> _fetchPendingIds(String tableName, {required int limit}) async {
    return await db.fetchPendingRecordIds(
      tableName: tableName,
      limit: limit,
    );
  }

  /// Bulk updates the `hydration_status` for a specific set of IDs.
  Future<void> _updateHydrationStatus(
    String tableName,
    List<String> ids,
    HydrationStatus status,
  ) async {
    await db.bulkUpdateHydrationStatus(
      tableName: tableName,
      ids: ids,
      status: status,
    );
  }

  /// Applies sparse patch records to SQLite using [IHydrationDatabase.upsertSparsePatch].
  Future<void> _applyPatches({
    required String tableName,
    required List<Map<String, dynamic>> patches,
    required List<DatabaseField> fields,
  }) async {
    for (final rawPatch in patches) {
      final envelope = PatchEnvelope.fromMap(rawPatch);
      final id = envelope.idOrNull;
      if (id == null) continue;

      if (envelope.isDeleted) {
        await db.purgeHydrationTasks(tableName, id);
        await db.deleteRecord(tableName, id);
        continue;
      }

      final typedPatch = envelope.extractFields(fields);

      await db.upsertSparsePatch(
        id: id,
        patch: typedPatch,
        status: HydrationStatus.done,
      );
    }
  }

  static const Map<String, Set<String>> _summaryFieldsByTable = {
    'songs': {'title', 'artist'},
    'user_profiles': {'handle', 'created_at'},
    'albums': {'title', 'artist_id'},
    'artists': {'name'},
  };

  /// Filters all table fields down to those designated for eager summary background hydration.
  List<DatabaseField> _getBackgroundFields(String tableName) {
    final summaryNames = _summaryFieldsByTable[tableName];
    if (summaryNames != null) {
      return _resolveTableFields(tableName)
          .where((f) => summaryNames.contains(f.columnName))
          .toList();
    }
    return _resolveTableFields(tableName)
        .where((f) =>
            f.weight == PayloadWeight.scalar &&
            f.columnName != 'id' &&
            f.columnName != 'hydration_status')
        .toList();
  }

  /// Maps a raw table name string to its corresponding generated [DatabaseField] enum list.
  List<DatabaseField> _resolveTableFields(String tableName) {
    return db.getTableFields(tableName);
  }
}

/// Backwards-compatible alias for [HydrationDrainWorker].
typedef BackgroundSyncWorker = HydrationDrainWorker;