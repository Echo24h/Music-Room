import 'package:flutter_test/flutter_test.dart';
import 'package:hydration/hydration_internal.dart';

class MockLruStorage implements IAssetStorageRepository {
  final Map<String, ({List<int> bytes, DateTime modified})> files = {};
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
    files[path] = (bytes: bytes, modified: DateTime.now());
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
    files[path] = (bytes: bytes, modified: DateTime.now());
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
  Future<void> touchAsset(String relativePath) async {
    final entry = files[relativePath];
    if (entry != null) {
      files[relativePath] = (bytes: entry.bytes, modified: DateTime.now());
    }
  }

  @override
  Future<List<({String relativePath, int sizeBytes, DateTime lastModified})>> listAssetFiles(
    String subDirectory,
  ) async {
    return files.entries
        .where((e) => e.key.startsWith(subDirectory))
        .map((e) => (
              relativePath: e.key,
              sizeBytes: e.value.bytes.length,
              lastModified: e.value.modified,
            ))
        .toList();
  }
}

class MockLruDao implements IAssetHydrationDao {
  final List<String> clearedPointers = [];

  @override
  Future<void> clearAssetPointer({required String relativePath}) async {
    clearedPointers.add(relativePath);
  }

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

  @override
  Future<Set<String>> fetchAllActiveAssetPaths() async => {};
}

void main() {
  late MockLruStorage storage;
  late MockLruDao dao;

  setUp(() {
    storage = MockLruStorage();
    dao = MockLruDao();
  });

  test('Does not prune files when total storage is below quota', () async {
    // 3 files of 100 bytes each = 300 bytes. Quota max is 500 bytes.
    final policy = AssetQuotaPolicy.constrained(maxSizeBytes: 500, targetSizeBytes: 250);
    final pruner = AssetLruCachePruner(storage: storage, dao: dao, policy: policy);

    await storage.saveAssetBytes(subDirectory: 'assets', recordId: 'f1', bytes: List.filled(100, 0));
    await storage.saveAssetBytes(subDirectory: 'assets', recordId: 'f2', bytes: List.filled(100, 0));
    await storage.saveAssetBytes(subDirectory: 'assets', recordId: 'f3', bytes: List.filled(100, 0));

    final reclaimed = await pruner.pruneToQuota(subDirectory: 'assets');

    expect(reclaimed, equals(0));
    expect(storage.deleted, isEmpty);
    expect(dao.clearedPointers, isEmpty);
  });

  test('Prunes oldest files when total storage exceeds maxSizeBytes until targetSizeBytes', () async {
    // 5 files of 100 bytes = 500 bytes. Quota max is 400 bytes, target is 250 bytes.
    final policy = AssetQuotaPolicy.constrained(maxSizeBytes: 400, targetSizeBytes: 250);
    final pruner = AssetLruCachePruner(storage: storage, dao: dao, policy: policy);

    final now = DateTime.now();

    // Create 5 files with explicit staggered modification timestamps
    storage.files['assets/old_1.bin'] = (bytes: List.filled(100, 0), modified: now.subtract(const Duration(hours: 5)));
    storage.files['assets/old_2.bin'] = (bytes: List.filled(100, 0), modified: now.subtract(const Duration(hours: 4)));
    storage.files['assets/mid_3.bin'] = (bytes: List.filled(100, 0), modified: now.subtract(const Duration(hours: 3)));
    storage.files['assets/new_4.bin'] = (bytes: List.filled(100, 0), modified: now.subtract(const Duration(hours: 2)));
    storage.files['assets/new_5.bin'] = (bytes: List.filled(100, 0), modified: now.subtract(const Duration(hours: 1)));

    // Total: 500 bytes > 400 bytes. Eviction must reduce to <= 250 bytes (requires removing 3 files = 300 bytes)
    final reclaimed = await pruner.pruneToQuota(subDirectory: 'assets');

    expect(reclaimed, equals(300));
    expect(storage.deleted, equals(['assets/old_1.bin', 'assets/old_2.bin', 'assets/mid_3.bin']));
    expect(dao.clearedPointers, equals(['assets/old_1.bin', 'assets/old_2.bin', 'assets/mid_3.bin']));

    // Remaining files are the 2 newest
    final remaining = await storage.listAssetFiles('assets');
    expect(remaining.length, equals(2));
    expect(remaining.map((f) => f.relativePath), containsAll(['assets/new_4.bin', 'assets/new_5.bin']));
  });
}
