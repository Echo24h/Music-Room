import 'package:flutter_test/flutter_test.dart';
import 'package:hydration/hydration_internal.dart';
import 'fakes/fake_hydration_database.dart';

class MockPatchApiClient implements PatchApiClient {
  final List<String> requestedIds = [];
  final Map<String, List<Map<String, dynamic>>> tablePatches = {};

  @override
  Future<List<Map<String, dynamic>>> fetchPatch({
    required String table,
    List<String>? ids,
    Set<String>? fieldMask,
    Map<String, Set<String>>? requests,
  }) async {
    if (ids != null) requestedIds.addAll(ids);
    return tablePatches[table] ?? [];
  }
}

void main() {
  group('JitHydrationEngine with IHydrationDatabase', () {
    late FakeHydrationDatabase db;
    late MockPatchApiClient api;
    late JitHydrationEngine engine;

    const titleField = TestDatabaseField(tableName: 'songs', columnName: 'title');
    const lyricsField = TestDatabaseField(tableName: 'songs', columnName: 'lyrics');

    setUp(() {
      db = FakeHydrationDatabase();
      db.registerTable('songs', [titleField, lyricsField]);
      api = MockPatchApiClient();
      engine = JitHydrationEngine(db, api);
    });

    test('buffers requests and flushes them on debounce or immediate', () async {
      api.tablePatches['songs'] = [
        {'id': 'song_jit_1', 'title': 'JIT Title 1', 'lyrics': 'JIT Lyrics 1'},
      ];

      engine.request(
        table: 'songs',
        id: 'song_jit_1',
        immediate: true,
      );

      // Wait for async flush execution
      await Future.delayed(const Duration(milliseconds: 50));

      expect(api.requestedIds, contains('song_jit_1'));

      final row = await db.fetchSparseRow(
        tableName: 'songs',
        id: 'song_jit_1',
        columns: ['title', 'lyrics'],
      );
      expect(row?['title'], equals('JIT Title 1'));
      expect(row?['lyrics'], equals('JIT Lyrics 1'));
    });
  });
}
