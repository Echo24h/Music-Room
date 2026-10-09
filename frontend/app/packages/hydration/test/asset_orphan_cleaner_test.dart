// test/asset_orphan_cleaner_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:hydration/hydration_internal.dart';

class MockOrphanStorage implements IAssetStorageRepository {
  final Map<String, List<int>> files = {};
  final List<String> deleted = [];

  @override
  Future<({String relativePath, String contentHash})> saveAssetBytes({
    required String subDirectory,
    required String recordId,
    required List<int> bytes,
    String? contentType,
    String? urlPath,
  }) async {
    final path = '$subDirectory/$recordId.bin';
    files[path] = bytes;
    return (relativePath: path, contentHash: 'hash_$recordId');
  }

  @override
  Future<({String relativePath, String contentHash})> saveAssetStream({
    required String subDirectory,
    required String recordId,
    required Stream<List<int>> byteStream,
    int? contentLength,
    String? contentType,
    String? urlPath,
    AssetDownloadProgress? onProgress,
  }) async {
    final bytes = <int>[];
    await for (final chunk in byteStream) {
      bytes.addAll(chunk);
    }
    final path = '$subDirectory/$recordId.bin';
    files[path] = bytes;
    return (relativePath: path, contentHash: 'hash_$recordId');
  }

  @override
  Future<void> deleteAsset(String relativePath) async {
    deleted.add(relativePath);
    files.remove(relativePath);
  }

  @override
  String getAbsolutePath(String relativePath) => '/tmp/$relativePath';

  @override
  Future<void> touchAsset(String relativePath) async {}

  @override
  Future<List<({String relativePath, int sizeBytes, DateTime lastModified})>> listAssetFiles(
    String subDirectory,
  ) async {
    return files.entries
        .where((e) => e.key.startsWith(subDirectory))
        .map((e) => (
              relativePath: e.key,
              sizeBytes: e.value.length,
              lastModified: DateTime.now(),
            ))
        .toList();
  }
}

class MockOrphanDao implements IAssetHydrationDao {
  Set<String> activePaths = {};

  @override
  Future<Set<String>> fetchAllActiveAssetPaths() async => activePaths;

  @override
  Future<void> clearAssetPointer({required String relativePath}) async {}

  @override
  Future<void> commitAssetHydration({
    required String table,
    required String recordId,
    required DatabaseField field,
    required String relativePath,
  }) async {}

  @override
  Future<String?> fetchCurrentLocalPath({
    required String table,
    required String recordId,
    required DatabaseField field,
  }) async => null;

  @override
  Future<void> markQueueCompleted({
    required String table,
    required String recordId,
    required String fieldName,
  }) async {}
}

void main() {
  late MockOrphanStorage storage;
  late MockOrphanDao dao;
  late AssetOrphanCleaner cleaner;

  setUp(() {
    storage = MockOrphanStorage();
    dao = MockOrphanDao();
    cleaner = AssetOrphanCleaner(storage: storage, dao: dao);
  });

  test('Deletes nothing when all files on disk are actively referenced in SQLite', () async {
    storage.files['assets/song_1.png'] = List.filled(200, 0);
    storage.files['assets/song_2.png'] = List.filled(300, 0);

    dao.activePaths = {'assets/song_1.png', 'assets/song_2.png'};

    final reclaimed = await cleaner.cleanOrphans(subDirectory: 'assets');

    expect(reclaimed, equals(0));
    expect(storage.deleted, isEmpty);
    expect(storage.files.length, equals(2));
  });

  test('Deletes orphan files not present in active SQLite paths and reclaims disk space', () async {
    // 4 files on disk: 2 active, 2 orphans (e.g. from deleted records)
    storage.files['assets/active_1.png'] = List.filled(200, 0);
    storage.files['assets/active_2.png'] = List.filled(300, 0);
    storage.files['assets/orphan_3.png'] = List.filled(150, 0);
    storage.files['assets/orphan_4.png'] = List.filled(250, 0);

    dao.activePaths = {'assets/active_1.png', 'assets/active_2.png'};

    final reclaimed = await cleaner.cleanOrphans(subDirectory: 'assets');

    // 150 + 250 = 400 bytes reclaimed
    expect(reclaimed, equals(400));
    expect(storage.deleted, containsAll(['assets/orphan_3.png', 'assets/orphan_4.png']));
    expect(storage.deleted.length, equals(2));

    // Active files preserved on disk
    expect(storage.files.keys, containsAll(['assets/active_1.png', 'assets/active_2.png']));
    expect(storage.files.containsKey('assets/orphan_3.png'), isFalse);
    expect(storage.files.containsKey('assets/orphan_4.png'), isFalse);
  });
}
