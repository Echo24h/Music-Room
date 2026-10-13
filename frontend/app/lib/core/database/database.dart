import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:fixnum/fixnum.dart';
import 'package:chihuahua/chihuahua.dart';


import 'queries/hydration_queries.dart';

import 'package:app/gen/music_room/v1/services/aggregate_base.dart';
import 'package:app/gen/music_room/v1/services/aggregate_mixins.dart';
import 'package:app/gen/music_room/v1/services/chihuahua_app_database_contract.dart';

import 'package:app/gen/music_room/v1/dto/playlist.model.dart';
import 'package:app/gen/music_room/v1/services/playlist/playlist_persistence.dart';
import 'package:app/gen/music_room/v1/services/playlist/playlist_state.dart';

import 'package:app/gen/music_room/v1/dto/event.model.dart';
import 'package:app/gen/music_room/v1/services/event/event_persistence.dart';
import 'package:app/gen/music_room/v1/services/event/event_state.dart';

import 'package:app/gen/music_room/v1/services/user/user_persistence.dart';
import 'package:app/gen/music_room/v1/services/user/user_state.dart';
import 'type_converters.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:flutter/material.dart' hide Table;
// import 'package:path/path.dart' as p;

import 'package:protobuf/protobuf.dart';


part 'app_database_contract.dart';
part 'playlist_persistence_adapter.dart';
part 'event_persistence_adapter.dart';
part 'user_persistence_adapter.dart';
part 'database.g.dart';
part 'database.fields.dart';
part 'database.migrations.dart';

// =============================================================================
// DATABASE DEFINITION & LIFECYCLE
// =============================================================================

@DriftDatabase(
  include: {
    './schemas/_schema.drift',
    './commands/_commands.drift',
    './queries/session_queries.drift',
  },
)
class AppDatabase extends _$AppDatabase
    implements IHydrationDatabase, AppDatabaseContract<AppDatabase>, ChihuahuaAppDatabaseContract<AppDatabase> {
  static const String _keyLastSequenceId = 'last_known_sequence_id';
  static const String _keyLastServerOffset = 'last_server_offset_ms';

  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  Future<AppDatabase> get database async => this;

  @override
  Future<void> init() async {
    await customSelect('SELECT 1').get();
  }

  @override
  Future<void> dispose() async {
    await close();
  }

  // ============================================================================
  // Queue Read Operations
  // ============================================================================

  @override
  Future<List<ChihuahuaQueuedItem>> getAll() async {
    final rows =
        await (select(outboxQueue)..orderBy([(tbl) => OrderingTerm.asc(tbl.queueSequence)])).get();

    return rows.map((row) {
      return QueuedRequest.fromMap({
        'id': row.id,
        'queueSequence': row.queueSequence,
        'commandType': row.commandType,
        'payloadBytes': row.payloadBytes,
        'headers': row.headers,
      });
    }).toList();
  }

  @override
  Future<List<ChihuahuaQueuedItem>> getUnackedByStreamId(String streamId) async {
    final all = await getAll();
    return all.where((item) {
      final h = item.headers;
      return h.customHeaders['x-stream-id'] == streamId ||
          h.customHeaders['stream_id'] == streamId ||
          h.requestId == streamId;
    }).toList();
  }

  // ============================================================================
  // Queue Write & Mutation Operations
  // ============================================================================

  @override
  Future<void> enqueue(ChihuahuaQueuedItem item) async {
    final headersString = jsonEncode(item.headers.toProtoHeaders());

    await into(outboxQueue).insertOnConflictUpdate(
      OutboxQueueCompanion.insert(
        id: item.id,
        commandType: item.commandType,
        payloadBytes: item.payloadBytes,
        headers: headersString,
      ),
    );
  }

  @override
  Future<void> incrementRetryCount(String commandId) async {
    final query = select(outboxQueue)..where((tbl) => tbl.id.equals(commandId));
    final existing = await query.getSingleOrNull();

    if (existing != null && existing.headers.isNotEmpty) {
      try {
        final headersMap = jsonDecode(existing.headers) as Map<String, dynamic>;
        final currentRetries =
            int.tryParse(headersMap[HeaderKeys.retryCount]?.toString() ?? '0') ?? 0;
        headersMap[HeaderKeys.retryCount] = (currentRetries + 1).toString();

        final updatedHeaders = jsonEncode(headersMap);

        await (update(outboxQueue)..where((tbl) => tbl.id.equals(commandId)))
            .write(OutboxQueueCompanion(headers: Value(updatedHeaders)));
      } catch (_) {
        // Corrupted headers, skip
      }
    }
  }

  @override
  Future<void> remove(String commandId) async {
    await (delete(outboxQueue)..where((tbl) => tbl.id.equals(commandId))).go();
  }

  @override
  Future<void> clear() async {
    await transaction(() async {
      await delete(outboxQueue).go();
      await delete(sessionMetadata).go();
    });
  }

  // ============================================================================
  // Sequence ID & Clock Watermarks
  // ============================================================================

  @override
  Future<Int64> getLastSequenceId() async {
    final query = select(sessionMetadata)..where((tbl) => tbl.key.equals(_keyLastSequenceId));
    final row = await query.getSingleOrNull();

    if (row == null || row.value.isEmpty) return Int64.ZERO;
    return Int64.tryParseInt(row.value) ?? Int64.ZERO;
  }

  @override
  Future<void> saveLastSequenceId(Int64 sequenceId) async {
    await into(sessionMetadata).insertOnConflictUpdate(
      SessionMetadataCompanion.insert(
        key: _keyLastSequenceId,
        value: sequenceId.toString(),
      ),
    );
  }

  @override
  Future<Int64> getLastServerOffset() async {
    final query = select(sessionMetadata)..where((tbl) => tbl.key.equals(_keyLastServerOffset));
    final row = await query.getSingleOrNull();

    if (row == null || row.value.isEmpty) return Int64.ZERO;
    return Int64.tryParseInt(row.value) ?? Int64.ZERO;
  }

  @override
  Future<void> saveServerOffset(Int64 serverOffsetMs) async {
    await into(sessionMetadata).insertOnConflictUpdate(
      SessionMetadataCompanion.insert(
        key: _keyLastServerOffset,
        value: serverOffsetMs.toString(),
      ),
    );
  }

  /// Returns the current local Lamport clock watermark pair (clock + clientId).
  @override
  Future<ClockBarrier<Int64>> getLamportClock() async {
    final query = select(sessionMetadata)..where((tbl) => tbl.key.equals('lamport_clock'));
    final row = await query.getSingleOrNull();

    final clientId = await getClientId();
    if (row == null || row.value.isEmpty) {
      return (clock: Int64.ZERO, clientId: clientId);
    }
    const converter = ClockBarrierConverter();
    try {
      return converter.fromSql(row.value);
    } catch (_) {
      final clock = Int64.tryParseInt(row.value) ?? Int64.ZERO;
      return (clock: clock, clientId: clientId);
    }
  }

  /// Atomically updates the Lamport clock watermark pair if [barrier] dominates the current barrier.
  @override
  Future<void> saveLamportClock(ClockBarrier<Int64> barrier) async {
    const converter = ClockBarrierConverter();
    await into(sessionMetadata).insertOnConflictUpdate(
      SessionMetadataCompanion.insert(
        key: 'lamport_clock',
        value: converter.toSql(barrier),
      ),
    );
  }

  /// Returns the active clientId from session metadata, falling back to '0'.
  Future<String> getClientId() async {
    final query = select(sessionMetadata)..where((tbl) => tbl.key.equals('clientId'));
    final row = await query.getSingleOrNull();
    return (row != null && row.value.isNotEmpty) ? row.value : '0';
  }

  /// Persists the active clientId to session metadata.
  Future<void> saveClientId(String clientId) async {
    await into(sessionMetadata).insertOnConflictUpdate(
      SessionMetadataCompanion.insert(
        key: 'clientId',
        value: clientId,
      ),
    );
  }

  @override
  Future<R> runInTransaction<R>(Future<R> Function() action) => transaction(action);

  /// Target schema version derived dynamically from available migration assets.
  @override
  int get schemaVersion => MigrationRegistry.targetSchemaVersion;

  /// Default SQLite connection configured via [drift_flutter].
  static QueryExecutor _openConnection() {
    // printDatabasePath();
    return driftDatabase(name: 'patches_db');
  }

  // static Future<void> printDatabasePath() async {
  //   final dir = await getApplicationDocumentsDirectory();
  //   final dbPath = p.join(dir.path, 'patches_db.sqlite');
  //   debugPrint('SQLite path: $dbPath');
  // }

  // ---------------------------------------------------------------------------
  // Migration Strategy
  // ---------------------------------------------------------------------------

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) async {
          // Builds all tables and indices declared in tables.drift on clean installs
          await migrator.createAll();
        },
        onUpgrade: (migrator, from, to) async {
          await _applyMigrationDeltas(from: from, to: to);
        },
        beforeOpen: (details) async {
          await _configurePragmas();
        },
      );

  /// Configures SQLite runtime flags for performance and relational integrity.
  Future<void> _configurePragmas() async {
    await customStatement('PRAGMA foreign_keys = ON;');
    await customStatement('PRAGMA journal_mode = WAL;');
  }

  /// Sequentially executes pending SQL migration scripts inside atomic transactions.
  Future<void> _applyMigrationDeltas({
    required int from,
    required int to,
  }) async {
    for (var version = from; version < to; version++) {
      final deltaIndex = version - 1;
      if (deltaIndex >= MigrationRegistry.files.length) break;

      final assetPath = MigrationRegistry.files[deltaIndex];
      final statements = await MigrationRegistry.loadStatements(assetPath);

      // Rollback the entire version step if any single statement fails
      await transaction(() async {
        for (final sql in statements) {
          await customStatement(sql);
        }
      });
    }
  }

  // ===========================================================================
  // SCHEMA METADATA LOOKUP
  // ===========================================================================

  /// O(1) in-memory cache mapping SQLite table names (e.g. 'songs') to Drift's TableInfo.
  ///
  /// Necessary for notifying reactive [watch] streams during raw custom SQL mutations.
  late final Map<String, TableInfo<Table, dynamic>> _tableLookup = {
    for (final entity in allSchemaEntities.whereType<TableInfo<Table, dynamic>>())
      entity.actualTableName: entity,
  };

  /// Resolves the underlying [TableInfo] metadata for a given table name.
  TableInfo<Table, dynamic> _resolveTableInfo(String tableName) {
    final tableInfo = _tableLookup[tableName];
    if (tableInfo == null) {
      throw ArgumentError(
        'Table "$tableName" is not registered in AppDatabase schema entities.',
      );
    }
    return tableInfo;
  }

  /// Determines the target table name from the patch map keys or fallback metadata.
  String _determineTargetTable<T extends DatabaseField>(
    Map<T, dynamic> patch,
    HydrationStatus? status,
  ) {
    if (patch.keys.isNotEmpty) {
      return patch.keys.first.tableName;
    }
    if (status != null && GeneratedTableSelectors.tableMap.keys.isNotEmpty) {
      return GeneratedTableSelectors.tableMap.keys.first;
    }
    throw ArgumentError(
      'Cannot determine table name for an empty patch without context.',
    );
  }

  // ===========================================================================
  // SPARSE HYDRATION & UPSERT OPERATIONS
  // ===========================================================================

  /// Performs a dynamic partial update or insert on a row by its primary key [id].
  ///
  /// * Preserves unmentioned fields (sparse update).
  /// * Automatically records [status] in the `hydration_status` column if provided.
  /// * Notifies Drift reactive stream queries targeting the mutated table.
  @override
  Future<void> upsertSparsePatch<T extends DatabaseField>({
    required String id,
    required Map<T, dynamic> patch,
    HydrationStatus? status,
  }) async {
    if (patch.isEmpty && status == null) return;

    final tableName = _determineTargetTable(patch, status);
    final tableInfo = _resolveTableInfo(tableName);

    // Build raw column map: { 'column_name': value }
    final columnUpdates = <String, dynamic>{
      for (final entry in patch.entries) entry.key.columnName: entry.value,
    };

    if (status != null && tableInfo.columnsByName.containsKey('hydration_status')) {
      columnUpdates['hydration_status'] = status.index;
    }

    // 1. Attempt partial UPDATE
    final rowsAffected = await _executeSparseUpdate(
      tableInfo: tableInfo,
      id: id,
      columnUpdates: columnUpdates,
    );

    // 2. If record does not exist yet, perform fresh INSERT
    if (rowsAffected == 0) {
      await _executeSparseInsert(
        tableInfo: tableInfo,
        id: id,
        columnUpdates: columnUpdates,
      );
    }
  }

  /// Updates existing row matching [id] with [columnUpdates].
  Future<int> _executeSparseUpdate({
    required TableInfo<Table, dynamic> tableInfo,
    required String id,
    required Map<String, dynamic> columnUpdates,
  }) async {
    final tableName = tableInfo.actualTableName;
    final columns = columnUpdates.keys.toList();
    final assignments = columns.map((col) => '$col = ?').join(', ');
    final sql = 'UPDATE $tableName SET $assignments WHERE id = ?;';
    final variables = [...columns.map((col) => columnUpdates[col]), id];

    return await customUpdate(
      sql,
      variables: variables.map((v) => Variable(v)).toList(),
      updates: {tableInfo},
    );
  }

  /// Inserts a new row with [id] and all provided [columnUpdates].
  Future<void> _executeSparseInsert({
    required TableInfo<Table, dynamic> tableInfo,
    required String id,
    required Map<String, dynamic> columnUpdates,
  }) async {
    final tableName = tableInfo.actualTableName;
    final cols = Map<String, dynamic>.from(columnUpdates);

    // Provide sensible default non-null values via GeneratedTableRegistry
    final defaults = GeneratedTableRegistry.generateSparseDefaults(tableName, id);
    for (final entry in defaults.entries) {
      cols.putIfAbsent(entry.key, () => entry.value);
    }

    // Generic fallback for any other non-nullable columns missing a default value
    for (final col in tableInfo.$columns) {
      if (col.name == 'id') continue;
      if (!col.$nullable && col.defaultValue == null && !cols.containsKey(col.name)) {
        switch (col.type) {
          case DriftSqlType.string:
            cols[col.name] = '';
            break;
          case DriftSqlType.int:
            cols[col.name] = 0;
            break;
          case DriftSqlType.bigInt:
            cols[col.name] = BigInt.zero;
            break;
          case DriftSqlType.bool:
            cols[col.name] = false;
            break;
          case DriftSqlType.dateTime:
            cols[col.name] = DateTime.now();
            break;
          case DriftSqlType.blob:
            cols[col.name] = <int>[];
            break;
          case DriftSqlType.double:
            cols[col.name] = 0.0;
            break;
          default:
            break;
        }
      }
    }

    final insertCols = ['id', ...cols.keys];
    final placeholders = List.filled(insertCols.length, '?').join(', ');
    final sql = 'INSERT INTO $tableName (${insertCols.join(', ')}) VALUES ($placeholders);';
    final variables = [id, ...cols.values];

    await customInsert(
      sql,
      variables: variables.map((v) => Variable(v)).toList(),
      updates: {tableInfo},
    );
  }

  // ===========================================================================
  // RECORD DELETION & TOMBSTONE HELPERS
  // ===========================================================================

  /// Checks if a record in [tableName] is marked as soft-deleted (via `is_deleted` column).
  @override
  Future<bool> isRecordMarkedDeleted(String tableName, String id) async {
    final tableInfo = _resolveTableInfo(tableName);
    if (!tableInfo.columnsByName.containsKey('is_deleted')) {
      return false;
    }
    final rows = await customSelect(
      'SELECT is_deleted FROM $tableName WHERE id = ? LIMIT 1;',
      variables: [Variable<String>(id)],
      readsFrom: {tableInfo},
    ).get();
    if (rows.isEmpty) return false;
    final val = rows.first.data['is_deleted'];
    return val == true || val == 1;
  }

  /// Permanently deletes the record matching [id] from [tableName] and triggers reactive stream updates.
  @override
  Future<int> deleteRecord(String tableName, String id) async {
    final tableInfo = _resolveTableInfo(tableName);
    return await customUpdate(
      'DELETE FROM $tableName WHERE id = ?;',
      variables: [Variable<String>(id)],
      updates: {tableInfo},
    );
  }

  /// Purges all hydration queue tasks targeting [tableName] for record [id].
  @override
  Future<int> purgeHydrationTasks(String tableName, String id) async {
    return await (delete(hydrationQueue)
          ..where((t) => t.targetTable.equals(tableName) & t.recordId.equals(id)))
        .go();
  }

  // ===========================================================================
  // IHYDRATIONDATABASE IMPLEMENTATION
  // ===========================================================================

  @override
  List<DatabaseField> getTableFields(String table) =>
      GeneratedTableRegistry.fieldsByTable[table] ?? const [];

  @override
  List<String> getAllRegisteredTables() => GeneratedTableRegistry.fieldsByTable.keys.toList();

  @override
  DatabaseField? resolveField(String table, String fieldName) =>
      GeneratedTableRegistry.resolveField(table, fieldName);

  @override
  Future<int> getPendingQueueCount() async {
    final pendingCount = await (selectOnly(hydrationQueue)
          ..addColumns([hydrationQueue.id.count()])
          ..where(hydrationQueue.status.equals(HydrationStatus.pending.index)))
        .map((row) => row.read<int>(hydrationQueue.id.count()))
        .getSingle();
    return pendingCount ?? 0;
  }

  @override
  Future<List<HydrationQueueRecord>> fetchPendingQueueBatch({
    required int limit,
    int? currentTimestamp,
  }) async {
    final now = currentTimestamp ?? DateTime.now().millisecondsSinceEpoch;
    final rows = await (select(hydrationQueue)
          ..where((t) =>
              t.status.equals(HydrationStatus.pending.index) &
              (t.nextRetryAt.isNull() | t.nextRetryAt.isSmallerOrEqualValue(now)))
          ..limit(limit))
        .get();

    return rows
        .map((r) => HydrationQueueRecord(
              id: r.id.toString(),
              targetTable: r.targetTable,
              recordId: r.recordId,
              fieldName: r.fieldName,
              weight: r.weight,
              mode: r.mode,
              status: r.status,
              retryCount: r.retryCount,
              nextRetryAt: r.nextRetryAt,
              lastError: r.lastError,
              remoteUrl: r.remoteUrl,
              createdAt: r.createdAt,
            ))
        .toList();
  }

  @override
  Future<List<HydrationQueueRecord>> fetchInFlightQueueTasks() async {
    final rows = await (select(hydrationQueue)
          ..where((t) => t.status.isIn([
                HydrationStatus.pending.index,
                HydrationStatus.inProgress.index,
              ])))
        .get();

    return rows
        .map((r) => HydrationQueueRecord(
              id: r.id.toString(),
              targetTable: r.targetTable,
              recordId: r.recordId,
              fieldName: r.fieldName,
              weight: r.weight,
              mode: r.mode,
              status: r.status,
              retryCount: r.retryCount,
              nextRetryAt: r.nextRetryAt,
              lastError: r.lastError,
              remoteUrl: r.remoteUrl,
              createdAt: r.createdAt,
            ))
        .toList();
  }

  @override
  Future<int> resetInterruptedQueueTasks() async {
    return await HydrationQueries.resetInterruptedQueueTasks(this);
  }

  @override
  Future<void> updateQueueItemStatus({
    required String itemId,
    required HydrationStatus status,
    int? retryCount,
    int? nextRetryAt,
    String? lastError,
  }) async {
    final parsedId = int.tryParse(itemId);
    if (parsedId == null) return;

    await (update(hydrationQueue)..where((t) => t.id.equals(parsedId))).write(
      HydrationQueueCompanion(
        status: Value(status),
        retryCount: retryCount != null ? Value(retryCount) : const Value.absent(),
        nextRetryAt: Value(nextRetryAt),
        lastError: lastError != null ? Value(lastError) : const Value.absent(),
      ),
    );
  }

  @override
  Future<void> updateQueueStatus({
    required List<String> itemIds,
    required HydrationStatus status,
  }) async {
    final intIds = itemIds.map(int.tryParse).whereType<int>().toList();
    if (intIds.isEmpty) return;

    await (update(hydrationQueue)..where((t) => t.id.isIn(intIds))).write(
      HydrationQueueCompanion(status: Value(status)),
    );
  }

  @override
  Future<void> deleteQueueItems(List<String> itemIds) async {
    final intIds = itemIds.map(int.tryParse).whereType<int>().toList();
    if (intIds.isEmpty) return;

    await (delete(hydrationQueue)..where((t) => t.id.isIn(intIds))).go();
  }

  @override
  Future<void> enqueueTask({
    required String targetTable,
    required String recordId,
    required String fieldName,
    PayloadWeight weight = PayloadWeight.scalar,
    HydrationMode mode = HydrationMode.background,
    HydrationStatus status = HydrationStatus.pending,
    String? remoteUrl,
  }) async {
    await into(hydrationQueue).insertOnConflictUpdate(
      HydrationQueueCompanion.insert(
        targetTable: targetTable,
        recordId: recordId,
        fieldName: fieldName,
        weight: Value(weight),
        mode: Value(mode),
        status: Value(status),
        remoteUrl: Value(remoteUrl),
      ),
    );
  }

  @override
  Future<void> clearAssetPointer({required String relativePath}) async {
    for (final table in getAllRegisteredTables()) {
      final tableInfo = _resolveTableInfo(table);
      for (final col in tableInfo.$columns) {
        if (col.name.endsWith(HydrationQueries.localPathSuffix)) {
          await HydrationQueries.clearAssetPointerByPath(
            db: this,
            table: table,
            columnName: col.name,
            relativePath: relativePath,
          );
        }
      }
    }
  }

  @override
  Future<void> commitAssetHydration({
    required String table,
    required String recordId,
    required DatabaseField field,
    required String relativePath,
  }) async {
    await transaction(() async {
      final columnPath = HydrationQueries.resolveLocalPathColumn(field, this, table);
      await HydrationQueries.updateAssetPointer(
        db: this,
        table: table,
        recordId: recordId,
        columnPath: columnPath,
        relativePath: relativePath,
        status: HydrationStatus.done,
      );
      await markQueueCompleted(
        table: table,
        recordId: recordId,
        fieldName: field.columnName,
      );
    });
  }

  @override
  Future<String?> fetchCurrentLocalPath({
    required String table,
    required String recordId,
    required DatabaseField field,
  }) async {
    final columnPath = HydrationQueries.resolveLocalPathColumn(field, this, table);
    return await HydrationQueries.fetchCurrentLocalPath(
      db: this,
      table: table,
      recordId: recordId,
      columnPath: columnPath,
    );
  }

  @override
  Future<Set<String>> fetchAllActiveAssetPaths() async {
    final activePaths = <String>{};
    for (final table in getAllRegisteredTables()) {
      final tableInfo = _resolveTableInfo(table);
      for (final col in tableInfo.$columns) {
        if (col.name.endsWith(HydrationQueries.localPathSuffix)) {
          final paths = await HydrationQueries.fetchActiveAssetPaths(
            db: this,
            table: table,
            columnName: col.name,
          );
          activePaths.addAll(paths);
        }
      }
    }
    return activePaths;
  }

  @override
  Future<void> markQueueCompleted({
    required String table,
    required String recordId,
    required String fieldName,
  }) async {
    await (update(hydrationQueue)
          ..where((t) =>
              t.targetTable.equals(table) &
              t.recordId.equals(recordId) &
              t.fieldName.equals(fieldName)))
        .write(const HydrationQueueCompanion(status: Value(HydrationStatus.done)));
  }

  @override
  Future<Map<String, dynamic>?> fetchSparseRow({
    required String tableName,
    required String id,
    required Iterable<String> columns,
  }) async {
    return await HydrationQueries.fetchSparseRow(
      db: this,
      tableName: tableName,
      id: id,
      columns: columns,
    );
  }

  @override
  Future<List<String>> fetchPendingRecordIds({
    required String tableName,
    required int limit,
  }) async {
    return await HydrationQueries.fetchPendingRecordIds(
      db: this,
      tableName: tableName,
      limit: limit,
    );
  }

  @override
  Future<int> bulkUpdateHydrationStatus({
    required String tableName,
    required List<String> ids,
    required HydrationStatus status,
  }) async {
    return await HydrationQueries.bulkUpdateHydrationStatus(
      db: this,
      tableName: tableName,
      ids: ids,
      status: status,
    );
  }

  @override
  Future<List<String>> fetchAllRowIds({required String tableName}) async {
    return await HydrationQueries.fetchAllRowIds(
      db: this,
      tableName: tableName,
    );
  }

  @override
  Future<Set<String>> fetchExistingMatchingIds({
    required String tableName,
    required List<String> candidateIds,
  }) async {
    return await HydrationQueries.fetchExistingMatchingIds(
      db: this,
      tableName: tableName,
      candidateIds: candidateIds,
    );
  }

  /// Return the different path to the cover images.
  /// It can either be an image url or an image path to the image asset.
  Future<List<SessionMetadataData>> getAllPlaylistCoverUrls() async {
    return (select(sessionMetadata)..where((metadata) => metadata.key.like('cover:%'))).get();
  }

  /// Emits the relative on-disk path of a playlist's hydrated cover, or `null`
  /// while it has not been downloaded yet. Re-emits when hydration commits it.
  Stream<String?> watchPlaylistCoverPath(String playlistId) {
    return customSelect(
      'SELECT cover_local_path AS path FROM playlists WHERE aggregate_id = ? LIMIT 1;',
      variables: [Variable<String>(playlistId)],
      readsFrom: {playlists},
    ).watchSingleOrNull().map((row) => row?.read<String?>('path'));
  }

  @override
  EventPersistence createEventPersistence({ChihuahuaOutboxSerializer? serializer, OutboxDagTracker? dagTracker}) {
    return DriftEventPersistenceAdapter(
      this,
      serializer: serializer,
      dagTracker: dagTracker,
    );
  }

  @override
  PlaylistPersistence createPlaylistPersistence({ChihuahuaOutboxSerializer? serializer, OutboxDagTracker? dagTracker}) {
    return DriftPlaylistPersistenceAdapter(
      this,
      serializer: serializer,
      dagTracker: dagTracker,
    );
  }

  @override
  UserPersistence createUserPersistence({ChihuahuaOutboxSerializer? serializer, OutboxDagTracker? dagTracker}) {
   return DriftUserPersistenceAdapter(
      this,
      serializer: serializer,
      dagTracker: dagTracker,
    );
  }
}
