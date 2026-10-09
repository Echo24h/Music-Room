import 'package:hydration/hydration.dart';

class TestDatabaseField implements DatabaseField {
  @override
  final String tableName;
  @override
  final String columnName;
  @override
  final PayloadWeight weight;

  const TestDatabaseField({
    required this.tableName,
    required this.columnName,
    this.weight = PayloadWeight.scalar,
  });
}

class FakeHydrationDatabase implements IHydrationDatabase {
  final Map<String, List<DatabaseField>> tableFields = {};
  final Map<String, Map<String, Map<String, dynamic>>> tables = {};
  final List<HydrationQueueRecord> queue = [];
  final Map<String, String> assetPointers = {}; // 'table/id/column' -> relativePath
  int nextQueueId = 1;

  void registerTable(String name, List<DatabaseField> fields) {
    tableFields[name] = fields;
    tables.putIfAbsent(name, () => {});
  }

  @override
  List<DatabaseField> getTableFields(String table) => tableFields[table] ?? const [];

  @override
  List<String> getAllRegisteredTables() => tableFields.keys.toList();

  @override
  DatabaseField? resolveField(String table, String fieldName) {
    final fields = tableFields[table];
    if (fields == null) return null;
    for (final f in fields) {
      if (f.columnName == fieldName) return f;
    }
    return null;
  }

  @override
  Future<void> upsertSparsePatch<T extends DatabaseField>({
    required String id,
    required Map<T, dynamic> patch,
    HydrationStatus? status,
  }) async {
    for (final entry in patch.entries) {
      final field = entry.key;
      final table = field.tableName;
      final tableMap = tables.putIfAbsent(table, () => {});
      final row = tableMap.putIfAbsent(id, () => {'id': id});
      row[field.columnName] = entry.value;
      if (status != null) {
        row['hydration_status'] = status.index;
      }
    }
  }

  @override
  Future<bool> isRecordMarkedDeleted(String tableName, String id) async {
    final row = tables[tableName]?[id];
    return row?['is_deleted'] == true;
  }

  @override
  Future<int> deleteRecord(String tableName, String id) async {
    final removed = tables[tableName]?.remove(id);
    return removed != null ? 1 : 0;
  }

  @override
  Future<int> purgeHydrationTasks(String tableName, String id) async {
    final before = queue.length;
    queue.removeWhere((q) => q.targetTable == tableName && q.recordId == id);
    return before - queue.length;
  }

  @override
  Future<int> getPendingQueueCount() async {
    return queue.where((q) => q.status == HydrationStatus.pending).length;
  }

  @override
  Future<List<HydrationQueueRecord>> fetchPendingQueueBatch({
    required int limit,
    int? currentTimestamp,
  }) async {
    final now = currentTimestamp ?? DateTime.now().millisecondsSinceEpoch;
    return queue
        .where((q) =>
            q.status == HydrationStatus.pending &&
            (q.nextRetryAt == null || q.nextRetryAt! <= now))
        .take(limit)
        .toList();
  }

  @override
  Future<List<HydrationQueueRecord>> fetchInFlightQueueTasks() async {
    return queue
        .where((q) =>
            q.status == HydrationStatus.pending ||
            q.status == HydrationStatus.inProgress)
        .toList();
  }

  @override
  Future<int> resetInterruptedQueueTasks() async {
    var count = 0;
    for (var i = 0; i < queue.length; i++) {
      if (queue[i].status == HydrationStatus.inProgress) {
        queue[i] = HydrationQueueRecord(
          id: queue[i].id,
          targetTable: queue[i].targetTable,
          recordId: queue[i].recordId,
          fieldName: queue[i].fieldName,
          weight: queue[i].weight,
          mode: queue[i].mode,
          status: HydrationStatus.pending,
          retryCount: queue[i].retryCount,
          nextRetryAt: queue[i].nextRetryAt,
          lastError: queue[i].lastError,
          remoteUrl: queue[i].remoteUrl,
          createdAt: queue[i].createdAt,
        );
        count++;
      }
    }
    return count;
  }

  @override
  Future<void> updateQueueItemStatus({
    required String itemId,
    required HydrationStatus status,
    int? retryCount,
    int? nextRetryAt,
    String? lastError,
  }) async {
    final idx = queue.indexWhere((q) => q.id == itemId);
    if (idx != -1) {
      final old = queue[idx];
      queue[idx] = HydrationQueueRecord(
        id: old.id,
        targetTable: old.targetTable,
        recordId: old.recordId,
        fieldName: old.fieldName,
        weight: old.weight,
        mode: old.mode,
        status: status,
        retryCount: retryCount ?? old.retryCount,
        nextRetryAt: nextRetryAt,
        lastError: lastError ?? old.lastError,
        remoteUrl: old.remoteUrl,
        createdAt: old.createdAt,
      );
    }
  }

  @override
  Future<void> updateQueueStatus({
    required List<String> itemIds,
    required HydrationStatus status,
  }) async {
    for (final id in itemIds) {
      await updateQueueItemStatus(itemId: id, status: status);
    }
  }

  @override
  Future<void> deleteQueueItems(List<String> itemIds) async {
    final set = itemIds.toSet();
    queue.removeWhere((q) => set.contains(q.id));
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
    final record = HydrationQueueRecord(
      id: (nextQueueId++).toString(),
      targetTable: targetTable,
      recordId: recordId,
      fieldName: fieldName,
      weight: weight,
      mode: mode,
      status: status,
      remoteUrl: remoteUrl,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    queue.add(record);
  }

  @override
  Future<Map<String, dynamic>?> fetchSparseRow({
    required String tableName,
    required String id,
    required Iterable<String> columns,
  }) async {
    final row = tables[tableName]?[id];
    if (row == null) return null;
    final result = <String, dynamic>{'id': id};
    for (final col in columns) {
      result[col] = row[col];
    }
    return result;
  }

  @override
  Future<List<String>> fetchPendingRecordIds({
    required String tableName,
    required int limit,
  }) async {
    final tableMap = tables[tableName] ?? {};
    return tableMap.entries
        .where((e) => e.value['hydration_status'] == HydrationStatus.pending.index)
        .map((e) => e.key)
        .take(limit)
        .toList();
  }

  @override
  Future<int> bulkUpdateHydrationStatus({
    required String tableName,
    required List<String> ids,
    required HydrationStatus status,
  }) async {
    var count = 0;
    final tableMap = tables[tableName] ?? {};
    for (final id in ids) {
      final row = tableMap[id];
      if (row != null) {
        row['hydration_status'] = status.index;
        count++;
      }
    }
    return count;
  }

  @override
  Future<List<String>> fetchAllRowIds({required String tableName}) async {
    return (tables[tableName]?.keys.toList()) ?? [];
  }

  @override
  Future<Set<String>> fetchExistingMatchingIds({
    required String tableName,
    required List<String> candidateIds,
  }) async {
    final tableMap = tables[tableName] ?? {};
    return candidateIds.where(tableMap.containsKey).toSet();
  }

  @override
  Future<void> clearAssetPointer({required String relativePath}) async {
    assetPointers.removeWhere((k, v) => v == relativePath);
  }

  @override
  Future<void> commitAssetHydration({
    required String table,
    required String recordId,
    required DatabaseField field,
    required String relativePath,
  }) async {
    assetPointers['$table/$recordId/${field.columnName}'] = relativePath;
    await markQueueCompleted(
      table: table,
      recordId: recordId,
      fieldName: field.columnName,
    );
  }

  @override
  Future<Set<String>> fetchAllActiveAssetPaths() async {
    return assetPointers.values.toSet();
  }

  @override
  Future<String?> fetchCurrentLocalPath({
    required String table,
    required String recordId,
    required DatabaseField field,
  }) async {
    return assetPointers['$table/$recordId/${field.columnName}'];
  }

  @override
  Future<void> markQueueCompleted({
    required String table,
    required String recordId,
    required String fieldName,
  }) async {
    queue.removeWhere((q) =>
        q.targetTable == table &&
        q.recordId == recordId &&
        q.fieldName == fieldName);
  }

  @override
  Future<T> transaction<T>(Future<T> Function() action) => action();

  @override
  Future<void> close() async {}
}
