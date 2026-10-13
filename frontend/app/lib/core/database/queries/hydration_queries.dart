import 'package:drift/drift.dart';
import 'package:hydration/hydration.dart';
import 'package:meta/meta.dart';
import '../database.dart';

/// Centralizes raw SQL statements, column resolution, and dynamic Drift queries
/// across database operations.
///
/// Encapsulates direct database updates, custom selects, and sparse row queries
/// behind strongly-typed, reusable functions while sharing common private execution helpers.
abstract final class HydrationQueries {
  static const String localPathSuffix = '_local_path';
  static const String pathAlias = 'path';

  // ===========================================================================
  // SHARED PRIVATE HELPERS
  // ===========================================================================

  /// Resolves the Drift [TableInfo] metadata for a given table name.
  static TableInfo<Table, dynamic> _resolveTableInfo(AppDatabase db, String tableName) {
    return GeneratedTableSelectors.resolve(tableName)(db);
  }

  /// The single-column primary key of [tableInfo] (`aggregate_id` for aggregate
  /// roots, `id` for the legacy hydrated tables). Falls back to `id`.
  static String _pkColumn(TableInfo<Table, dynamic> tableInfo) {
    final pk = tableInfo.$primaryKey;
    return pk.length == 1 ? pk.first.name : 'id';
  }

  /// Executes a parameterized custom update and notifies reactive table listeners.
  static Future<int> _executeUpdate(
    AppDatabase db,
    String sql, {
    required List<Variable> variables,
    required TableInfo<Table, dynamic> tableInfo,
  }) async {
    return await db.customUpdate(
      sql,
      variables: variables,
      updates: {tableInfo},
    );
  }

  /// Executes a parameterized custom select and returns the resulting [QueryRow] list.
  static Future<List<QueryRow>> _executeSelect(
    AppDatabase db,
    String sql, {
    List<Variable> variables = const [],
    required TableInfo<Table, dynamic> tableInfo,
  }) async {
    return await db.customSelect(
      sql,
      variables: variables,
      readsFrom: {tableInfo},
    ).get();
  }

  // ===========================================================================
  // ASSET POINTER & PATH QUERIES
  // ===========================================================================

  /// Resolves the Drift [TableInfo] metadata for a given table name.
  @visibleForTesting
  static TableInfo<Table, dynamic> resolveTable(AppDatabase db, String table) =>
      _resolveTableInfo(db, table);

  /// Computes the disk path column name from a database field, favoring
  /// `_local_path` suffixed companion columns if present in schema.
  static String resolveLocalPathColumn(
    DatabaseField field, [
    AppDatabase? db,
    String? table,
  ]) {
    if (db != null && table != null) {
      final tableInfo = _resolveTableInfo(db, table);
      final suffixed = '${field.columnName}$localPathSuffix';
      if (tableInfo.columnsByName.containsKey(suffixed)) {
        return suffixed;
      }
      return field.columnName;
    }
    return '${field.columnName}$localPathSuffix';
  }

  /// Retrieves the relative storage path currently assigned to [columnPath] for [recordId] in [table].
  ///
  /// Returns `null` if the record does not exist or the column value is `NULL`.
  static Future<String?> fetchCurrentLocalPath({
    required AppDatabase db,
    required String table,
    required String recordId,
    required String columnPath,
  }) async {
    final tableInfo = _resolveTableInfo(db, table);
    final sql =
        'SELECT $columnPath AS $pathAlias FROM $table WHERE ${_pkColumn(tableInfo)} = ? LIMIT 1;';
    final rows = await _executeSelect(
      db,
      sql,
      variables: [Variable<String>(recordId)],
      tableInfo: tableInfo,
    );

    if (rows.isEmpty) return null;
    return rows.first.read<String?>('path');
  }

  /// Atomically updates a record's local asset storage pointer at [columnPath].
  ///
  /// If the target table defines a `hydration_status` column, it is also updated to [status].
  static Future<int> updateAssetPointer({
    required AppDatabase db,
    required String table,
    required String recordId,
    required String columnPath,
    required String relativePath,
    HydrationStatus? status = HydrationStatus.done,
  }) async {
    final tableInfo = _resolveTableInfo(db, table);
    final hasHydrationStatus = tableInfo.columnsByName.containsKey('hydration_status');

    if (hasHydrationStatus && status != null) {
      const sql = '''
      UPDATE %TABLE% 
      SET %COL% = ?, 
          hydration_status = ? 
      WHERE %PK% = ?;
      ''';
      final formattedSql = sql
          .replaceFirst('%TABLE%', table)
          .replaceFirst('%COL%', columnPath)
          .replaceFirst('%PK%', _pkColumn(tableInfo));

      return await _executeUpdate(
        db,
        formattedSql,
        variables: [
          Variable<String>(relativePath),
          Variable<int>(status.index),
          Variable<String>(recordId),
        ],
        tableInfo: tableInfo,
      );
    } else {
      const sql = 'UPDATE %TABLE% SET %COL% = ? WHERE %PK% = ?;';
      final formattedSql = sql
          .replaceFirst('%TABLE%', table)
          .replaceFirst('%COL%', columnPath)
          .replaceFirst('%PK%', _pkColumn(tableInfo));

      return await _executeUpdate(
        db,
        formattedSql,
        variables: [
          Variable<String>(relativePath),
          Variable<String>(recordId),
        ],
        tableInfo: tableInfo,
      );
    }
  }

  /// Resets the asset pointer column [columnName] to `NULL` for all rows matching [relativePath] in [table].
  static Future<int> clearAssetPointerByPath({
    required AppDatabase db,
    required String table,
    required String columnName,
    required String relativePath,
  }) async {
    final tableInfo = _resolveTableInfo(db, table);
    final sql = 'UPDATE $table SET $columnName = NULL WHERE $columnName = ?;';
    return await _executeUpdate(
      db,
      sql,
      variables: [Variable<String>(relativePath)],
      tableInfo: tableInfo,
    );
  }

  /// Fetches all non-null, non-empty asset path strings stored in [columnName] across [table].
  static Future<List<String>> fetchActiveAssetPaths({
    required AppDatabase db,
    required String table,
    required String columnName,
  }) async {
    final tableInfo = _resolveTableInfo(db, table);
    final sql = 'SELECT $columnName AS $pathAlias FROM $table WHERE $columnName IS NOT NULL;';
    final rows = await _executeSelect(
      db,
      sql,
      tableInfo: tableInfo,
    );

    final paths = <String>[];
    for (final row in rows) {
      final path = row.read<String?>('path');
      if (path != null && path.isNotEmpty) {
        paths.add(path);
      }
    }
    return paths;
  }

  // ===========================================================================
  // BACKGROUND DRAIN & STATUS QUERIES
  // ===========================================================================

  /// Returns row IDs for records in [tableName] where `hydration_status` is [HydrationStatus.pending].
  static Future<List<String>> fetchPendingRecordIds({
    required AppDatabase db,
    required String tableName,
    required int limit,
  }) async {
    final tableInfo = _resolveTableInfo(db, tableName);
    if (!tableInfo.columnsByName.containsKey('hydration_status')) {
      return const [];
    }

    final hasSummaryColumns = tableInfo.columnsByName.containsKey('title') &&
        tableInfo.columnsByName.containsKey('artist');

    final whereClause = hasSummaryColumns
        ? '(hydration_status = ? OR hydration_status = ? OR (title = \'\' AND artist = \'\'))'
        : '(hydration_status = ? OR hydration_status = ?)';

    final sql = 'SELECT id FROM $tableName WHERE $whereClause LIMIT ?;';

    final rows = await _executeSelect(
      db,
      sql,
      variables: [
        Variable<int>(HydrationStatus.pending.index),
        Variable<String>(HydrationStatus.pending.name),
        Variable<int>(limit),
      ],
      tableInfo: tableInfo,
    );

    return rows.map((r) => r.read<String>('id')).toList();
  }

  /// Bulk updates `hydration_status` for a specific list of record [ids] in [tableName].
  static Future<int> bulkUpdateHydrationStatus({
    required AppDatabase db,
    required String tableName,
    required List<String> ids,
    required HydrationStatus status,
  }) async {
    if (ids.isEmpty) return 0;

    final tableInfo = _resolveTableInfo(db, tableName);
    final placeholders = List.filled(ids.length, '?').join(', ');
    final sql = '''
    UPDATE $tableName 
    SET hydration_status = ? 
    WHERE id IN ($placeholders);
    ''';

    return await _executeUpdate(
      db,
      sql,
      variables: [
        Variable<int>(status.index),
        ...ids.map((id) => Variable<String>(id)),
      ],
      tableInfo: tableInfo,
    );
  }

  // ===========================================================================
  // SNAPSHOT RECOVERY & QUEUE QUERIES
  // ===========================================================================

  /// Resets all tasks in `hydration_queue` marked as [HydrationStatus.inProgress] back to [HydrationStatus.pending].
  static Future<int> resetInterruptedQueueTasks(AppDatabase db) async {
    return await db.customUpdate(
      'UPDATE hydration_queue SET status = ? WHERE status = ?;',
      variables: [
        Variable<int>(HydrationStatus.pending.index),
        Variable<int>(HydrationStatus.inProgress.index),
      ],
      updates: {db.hydrationQueue},
    );
  }

  /// Fetches all record IDs present in [tableName].
  static Future<List<String>> fetchAllRowIds({
    required AppDatabase db,
    required String tableName,
  }) async {
    final rows = await db.customSelect('SELECT id FROM $tableName;').get();
    return rows.map((r) => r.read<String>('id')).toList();
  }

  /// Checks which IDs in [candidateIds] currently exist in [tableName].
  static Future<Set<String>> fetchExistingMatchingIds({
    required AppDatabase db,
    required String tableName,
    required List<String> candidateIds,
  }) async {
    if (candidateIds.isEmpty) return const {};

    final placeholders = List.filled(candidateIds.length, '?').join(', ');
    final rows = await db
        .customSelect(
          'SELECT id FROM $tableName WHERE id IN ($placeholders);',
          variables: candidateIds.map((id) => Variable.withString(id)).toList(),
        )
        .get();

    return rows.map((r) => r.read<String>('id')).toSet();
  }

  // ===========================================================================
  // SPARSE JIT & ROW INSPECTION QUERIES
  // ===========================================================================

  /// Queries a record by [id] selecting only the specified [columns].
  static Future<Map<String, dynamic>?> fetchSparseRow({
    required AppDatabase db,
    required String tableName,
    required String id,
    required Iterable<String> columns,
  }) async {
    final tableInfo = _resolveTableInfo(db, tableName);
    final selectClause = ['id', ...columns].join(', ');
    final sql = 'SELECT $selectClause FROM $tableName WHERE id = ? LIMIT 1;';

    final rows = await _executeSelect(
      db,
      sql,
      variables: [Variable<String>(id)],
      tableInfo: tableInfo,
    );

    return rows.isEmpty ? null : rows.first.data;
  }

  /// Checks if a record has its `is_deleted` column set to true.
  static Future<bool> isRecordMarkedDeleted({
    required AppDatabase db,
    required String tableName,
    required String id,
  }) async {
    final tableInfo = _resolveTableInfo(db, tableName);
    if (!tableInfo.columnsByName.containsKey('is_deleted')) {
      return false;
    }

    final rows = await _executeSelect(
      db,
      'SELECT is_deleted FROM $tableName WHERE id = ? LIMIT 1;',
      variables: [Variable<String>(id)],
      tableInfo: tableInfo,
    );

    if (rows.isEmpty) return false;
    final val = rows.first.data['is_deleted'];
    return val == true || val == 1;
  }

  /// Permanently deletes the record matching [id] from [tableName].
  static Future<int> deleteRecordById({
    required AppDatabase db,
    required String tableName,
    required String id,
  }) async {
    final tableInfo = _resolveTableInfo(db, tableName);
    return await _executeUpdate(
      db,
      'DELETE FROM $tableName WHERE id = ?;',
      variables: [Variable<String>(id)],
      tableInfo: tableInfo,
    );
  }
}

/// Backwards compatibility alias for [HydrationQueries].
typedef AssetHydrationQueries = HydrationQueries;
