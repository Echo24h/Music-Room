import 'dart:async';

import 'annotations/hydration_annotation.dart';
import 'contracts/_contracts.dart';
import 'models/hydration.models.dart';

/// On-demand coordinator that checks local SQLite records for missing values
/// and fetches them synchronously through [PatchApiClient].
class HydrationEngine {
  final IHydrationDatabase db;
  final PatchApiClient client;

  HydrationEngine(this.db, this.client);

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Verifies whether the specified [requiredFields] are already present on disk.
  /// If any fields are NULL or absent, fetches them via the patch API and persists them.
  Future<void> hydrateIfMissing<T extends DatabaseField>({
    required String id,
    required Set<T> requiredFields,
  }) async {
    if (requiredFields.isEmpty) return;

    final tableName = requiredFields.first.tableName;
    final rowData = await _fetchCurrentRow(tableName, id, requiredFields);
    if (rowData == null) return;

    final missingFields = _identifyMissingFields(rowData, requiredFields);
    if (missingFields.isEmpty) return;

    await _fetchAndPersistPatch(
      tableName: tableName,
      id: id,
      missingFields: missingFields,
    );
  }

  // ---------------------------------------------------------------------------
  // Internal Verification & Fetch Helpers
  // ---------------------------------------------------------------------------

  /// Queries SQLite for only the columns requested by [requiredFields].
  Future<Map<String, dynamic>?> _fetchCurrentRow<T extends DatabaseField>(
    String tableName,
    String id,
    Set<T> requiredFields,
  ) async {
    final columnNames = requiredFields.map((f) => f.columnName);
    return await db.fetchSparseRow(
      tableName: tableName,
      id: id,
      columns: columnNames,
    );
  }

  /// Filters [requiredFields] to return only those whose database column is NULL.
  Set<T> _identifyMissingFields<T extends DatabaseField>(
    Map<String, dynamic> rowData,
    Set<T> requiredFields,
  ) {
    return requiredFields.where((field) {
      return rowData[field.columnName] == null;
    }).toSet();
  }

  /// Requests the sparse patch payload from the remote API and updates SQLite.
  Future<void> _fetchAndPersistPatch<T extends DatabaseField>({
    required String tableName,
    required String id,
    required Set<T> missingFields,
  }) async {
    final missingColumnNames = missingFields.map((f) => f.columnName).toSet();

    final patches = await client.fetchPatch(
      table: tableName,
      ids: [id],
      fieldMask: missingColumnNames,
    );

    for (final rawPatch in patches) {
      final envelope = PatchEnvelope.fromMap(rawPatch);
      final patchId = envelope.idOrNull;
      if (patchId == null) continue;

      // Check for authoritative server deletion tombstone (strictly is_deleted == true)
      if (envelope.isDeleted) {
        await db.purgeHydrationTasks(tableName, patchId);
        await db.deleteRecord(tableName, patchId);
        continue;
      }

      final typedPatch = envelope.extractFields(missingFields);

      await db.upsertSparsePatch(
        id: patchId,
        patch: typedPatch,
      );
    }
  }
}