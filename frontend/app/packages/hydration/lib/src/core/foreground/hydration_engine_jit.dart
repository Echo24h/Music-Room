import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../annotations/hydration_annotation.dart';
import '../../contracts/_contracts.dart';
import '../../models/hydration.models.dart';

/// Just-In-Time (JIT) foreground viewport hydration engine.
///
/// Buffers and deduplicates incoming entity hydration requests from active UI viewports,
/// applies a starvation-free debounce (or immediate dispatch on batch threshold),
/// fetches remote sparse patches, and applies delta updates to local SQLite storage.
class JitHydrationEngine implements IJitHydrationEngine {
  final IHydrationDatabase _db;
  final PatchApiClient _api;
  final DeletionPredicate? isPendingDeletion;
  final HydrationLogger _logger;

  /// Buffer mapping: `{ 'tableName': {'id1', 'id2', ...} }`
  final Map<String, Set<String>> _buffer = {};
  Timer? _debounceTimer;

  JitHydrationEngine(
    this._db,
    this._api, {
    this.isPendingDeletion,
    HydrationLogger? logger,
  }) : _logger = logger ?? HydrationLogger.shared;

  /// Number of currently buffered items waiting to be flushed across all tables.
  @visibleForTesting
  int get totalBufferedCount =>
      _buffer.values.fold(0, (sum, set) => sum + set.length);

  // ===========================================================================
  // BUFFERING & DISPATCH LIFECYCLE
  // ===========================================================================

  /// Enqueues an entity [id] for Just-In-Time hydration on [table].
  ///
  /// * Automatically flushes if [immediate] is true or if table batch reaches 8 items.
  /// * Otherwise debounces with a 25ms timer to consolidate rapid viewport scroll events.
  @override
  void request({
    required String table,
    required String id,
    Set<DatabaseField>? fields,
    bool immediate = false,
  }) {
    // Step 1: Add target record to table buffer (deduplicates naturally via Set)
    final set = _buffer.putIfAbsent(table, () => {});
    final isNew = set.add(id);

    if (isNew) {
      _logEnqueued(table, id, set.length);
    }

    // Step 2: Flush immediately if requested or threshold reached
    if (immediate || set.length >= 8) {
      _debounceTimer?.cancel();
      _debounceTimer = null;
      flush();
    } else {
      // Step 3: Starvation-free debounce timer (25ms)
      _debounceTimer ??= Timer(const Duration(milliseconds: 25), flush);
    }
  }

  /// Flushes all buffered items immediately across all tables in chunks of 200.
  @override
  Future<void> flush() async {
    // Step 1: Cancel active debounce timer and take snapshot of buffer
    _debounceTimer?.cancel();
    _debounceTimer = null;

    if (_buffer.isEmpty) return;

    final batch = Map<String, Set<String>>.from(_buffer);
    _buffer.clear();

    // Step 2: Process each table batch in bounded chunks
    for (final entry in batch.entries) {
      final table = entry.key;
      final ids = entry.value.toList();

      _logFlushing(table, ids.length);

      // Step 3: Split into chunks of 200 to prevent oversized SQL payloads
      for (var i = 0; i < ids.length; i += 200) {
        final chunk = ids.sublist(i, (i + 200 > ids.length) ? ids.length : i + 200);
        await _processChunk(table, chunk);
      }
    }
  }

  /// Discards all currently buffered items and halts any pending timers.
  @override
  @visibleForTesting
  void clearBuffer() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _buffer.clear();
  }

  // ===========================================================================
  // CHUNK PROCESSING & PERSISTENCE
  // ===========================================================================

  /// Executes remote fetch and SQLite persistence for a chunk of record [ids] in [table].
  Future<void> _processChunk(String table, List<String> ids) async {
    try {
      // Step 1: Exclude records pending deletion or marked with soft tombstone
      final activeIds = await _filterActiveIds(table, ids);
      if (activeIds.isEmpty) return;

      // Step 2: Query table schema fields from database interface
      final List<DatabaseField> tableFields = _db.getTableFields(table);

      // Step 3: Fetch remote sparse patch data via PatchApiClient
      final patches = await _api.fetchPatch(
        table: table,
        ids: activeIds,
        fieldMask: tableFields.map((f) => f.columnName).toSet(),
      );

      // Step 4: Persist individual patch records
      var persistedCount = 0;
      for (final patch in patches) {
        final persisted = await _persistPatchRecord(table, tableFields, patch);
        if (persisted) persistedCount++;
      }

      _logPersisted(table, persistedCount);
    } on HttpException catch (e) {
      // Step 5: Handle 404 Not Found by purging dead records from SQLite
      if (e.message.contains('404') || e.uri?.toString().contains('404') == true) {
        for (final id in ids) {
          await _db.purgeHydrationTasks(table, id);
          await _db.deleteRecord(table, id);
        }
        return;
      }
      rethrow;
    } catch (e, st) {
      debugPrint('JIT Hydration failed for $table. Error: $e\n$st');
      _logHydrationError(table, e);
    }
  }

  // ===========================================================================
  // PRIVATE RECORD PROCESSING HELPERS
  // ===========================================================================

  /// Filters out candidate [ids] that are currently marked as deleted in database or memory.
  Future<List<String>> _filterActiveIds(String table, List<String> ids) async {
    final activeIds = <String>[];
    for (final id in ids) {
      final isDeleted = isPendingDeletion != null
          ? await isPendingDeletion!(table, id)
          : await _db.isRecordMarkedDeleted(table, id);
      if (!isDeleted) {
        activeIds.add(id);
      }
    }
    return activeIds;
  }

  /// Evaluates and writes a single patch record, respecting authoritative deletion tombstones.
  Future<bool> _persistPatchRecord(
    String table,
    List<DatabaseField> tableFields,
    Map<String, dynamic> patch,
  ) async {
    final envelope = PatchEnvelope.fromMap(patch);
    if (!envelope.isValid) return false;

    // Check for authoritative server deletion tombstone (strictly is_deleted == true)
    if (envelope.isDeleted) {
      await _db.purgeHydrationTasks(table, envelope.id);
      await _db.deleteRecord(table, envelope.id);
      return false;
    }

    // Build typed patch dictionary matching schema
    final typedPatch = envelope.extractFields(
      tableFields.where((f) => f.columnName != 'id'),
    );

    // Persist sparse patch to SQLite
    await _db.upsertSparsePatch(
      id: envelope.id,
      patch: typedPatch,
      status: HydrationStatus.done,
    );
    return true;
  }

  // ===========================================================================
  // PRIVATE LOGGING HELPERS
  // ===========================================================================

  void _logEnqueued(String table, String id, int batchSize) {
    _logger.info(
      'JIT Viewport',
      'JIT Buffering: Enqueued "$id" for table "$table". Current batch size: $batchSize',
      {'table': table, 'id': id, 'batchSize': batchSize},
    );
  }

  void _logFlushing(String table, int count) {
    _logger.info(
      'JIT Viewport',
      'JIT Dispatch: Flushing $count buffered items for table "$table"...',
      {'table': table, 'count': count},
    );
  }

  void _logPersisted(String table, int persistedCount) {
    _logger.success(
      'JIT Viewport',
      'JIT Persisted: $persistedCount records in SQLite table "$table" updated with real-time patch values.',
      {'table': table, 'persistedCount': persistedCount},
    );
  }

  void _logHydrationError(String table, Object error) {
    _logger.error(
      'JIT Viewport',
      'JIT Hydration failed for table "$table": $error',
    );
  }
}