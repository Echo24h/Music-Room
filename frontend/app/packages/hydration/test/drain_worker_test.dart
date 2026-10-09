import 'package:flutter_test/flutter_test.dart';
import 'package:hydration/hydration_internal.dart';
import 'fakes/fake_hydration_database.dart';

class MockPatchApiClient implements PatchApiClient {
  final Map<String, List<Map<String, dynamic>>> tablePatches = {};

  @override
  Future<List<Map<String, dynamic>>> fetchPatch({
    required String table,
    List<String>? ids,
    Set<String>? fieldMask,
    Map<String, Set<String>>? requests,
  }) async {
    return tablePatches[table] ?? [];
  }
}

void main() {
  group('HydrationDrainWorker with IHydrationDatabase', () {
    late FakeHydrationDatabase db;
    late MockPatchApiClient api;
    late HydrationDrainWorker worker;

    const titleField = TestDatabaseField(tableName: 'songs', columnName: 'title');
    const artistField = TestDatabaseField(tableName: 'songs', columnName: 'artist');

    setUp(() {
      db = FakeHydrationDatabase();
      db.registerTable('songs', [titleField, artistField]);
      api = MockPatchApiClient();
      worker = HydrationDrainWorker(db, api);
    });

    test('drains pending queue items and commits patches to database', () async {
      await db.enqueueTask(
        targetTable: 'songs',
        recordId: 'song_1',
        fieldName: 'title',
      );

      api.tablePatches['songs'] = [
        {'id': 'song_1', 'title': 'Midnight City'},
      ];

      final processed = await worker.processPendingQueue();
      expect(processed, equals(1));

      final pendingCount = await db.getPendingQueueCount();
      expect(pendingCount, equals(0));

      final row = await db.fetchSparseRow(
        tableName: 'songs',
        id: 'song_1',
        columns: ['title'],
      );
      expect(row?['title'], equals('Midnight City'));
    });

    test('authoritatively removes records when patch has is_deleted == true', () async {
      await db.upsertSparsePatch(
        id: 'song_del',
        patch: {titleField: 'To Be Deleted'},
      );
      await db.enqueueTask(
        targetTable: 'songs',
        recordId: 'song_del',
        fieldName: 'title',
      );

      api.tablePatches['songs'] = [
        {'id': 'song_del', 'is_deleted': true},
      ];

      await worker.processPendingQueue();

      final row = await db.fetchSparseRow(
        tableName: 'songs',
        id: 'song_del',
        columns: ['title'],
      );
      expect(row, isNull);
    });
  });
}
