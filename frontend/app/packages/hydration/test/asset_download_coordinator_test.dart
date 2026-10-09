import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:hydration/hydration_internal.dart';
import 'fakes/fake_hydration_database.dart';

class InMemoryAssetStorage implements IAssetStorageRepository {
  final Map<String, List<int>> storedFiles = {};
  final Map<String, DateTime> modifiedTimes = {};
  final List<String> deletedFiles = [];

  @override
  Future<({String relativePath, String contentHash})> saveAssetBytes({
    required String subDirectory,
    required String recordId,
    required List<int> bytes,
    String? contentType,
    String? urlPath,
  }) async {
    final path = '$subDirectory/$recordId.png';
    storedFiles[path] = bytes;
    modifiedTimes[path] = DateTime.now();
    return (relativePath: path, contentHash: 'hash_${bytes.length}');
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
      if (onProgress != null && contentLength != null) {
        onProgress(bytes.length, contentLength);
      }
    }
    final path = '$subDirectory/$recordId.png';
    storedFiles[path] = bytes;
    modifiedTimes[path] = DateTime.now();
    return (relativePath: path, contentHash: 'hash_${bytes.length}');
  }

  @override
  Future<void> deleteAsset(String relativePath) async {
    deletedFiles.add(relativePath);
    storedFiles.remove(relativePath);
    modifiedTimes.remove(relativePath);
  }

  @override
  String getAbsolutePath(String relativePath) => '/tmp/$relativePath';

  @override
  Future<void> touchAsset(String relativePath) async {
    modifiedTimes[relativePath] = DateTime.now();
  }

  @override
  Future<List<({String relativePath, int sizeBytes, DateTime lastModified})>> listAssetFiles(
    String subDirectory,
  ) async {
    return storedFiles.entries
        .where((e) => e.key.startsWith(subDirectory))
        .map((e) => (
              relativePath: e.key,
              sizeBytes: e.value.length,
              lastModified: modifiedTimes[e.key] ?? DateTime.now(),
            ))
        .toList();
  }
}

class FakeAssetDao implements IAssetHydrationDao {
  String? currentPath;
  String? committedPath;
  bool isCompleted = false;

  @override
  Future<String?> fetchCurrentLocalPath({
    required String table,
    required String recordId,
    required DatabaseField field,
  }) async =>
      currentPath;

  @override
  Future<void> commitAssetHydration({
    required String table,
    required String recordId,
    required DatabaseField field,
    required String relativePath,
  }) async {
    committedPath = relativePath;
    currentPath = relativePath;
    isCompleted = true;
  }

  @override
  Future<void> markQueueCompleted({
    required String table,
    required String recordId,
    required String fieldName,
  }) async {
    isCompleted = true;
  }

  @override
  Future<void> clearAssetPointer({required String relativePath}) async {
    if (committedPath == relativePath) {
      committedPath = null;
    }
    if (currentPath == relativePath) {
      currentPath = null;
    }
  }

  @override
  Future<Set<String>> fetchAllActiveAssetPaths() async {
    final set = <String>{};
    if (committedPath != null) set.add(committedPath!);
    if (currentPath != null) set.add(currentPath!);
    return set;
  }
}

void main() {
  group('AssetDownloadCoordinator (ETag-free HTTP & Router Pipeline)', () {
    late InMemoryAssetStorage storage;
    late FakeAssetDao dao;
    const profilePhotoField = TestDatabaseField(
      tableName: 'user_profiles',
      columnName: 'profile_photo',
      weight: PayloadWeight.heavyBlob,
    );

    setUp(() {
      storage = InMemoryAssetStorage();
      dao = FakeAssetDao();
    });

    test('Downloads asset via direct HTTP GET and persists to disk without ETags', () async {
      final mockHttp = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.toString(), equals('http://cdn.example.com/photos/avatar.png'));
        // Verify NO ETag conditional headers were sent
        expect(request.headers.containsKey('If-None-Match'), isFalse);

        return http.Response.bytes(
          Uint8List.fromList([1, 2, 3, 4, 5]),
          200,
          headers: {'content-type': 'image/png'},
        );
      });

      final coordinator = AssetDownloadCoordinator(
        dao: dao,
        storage: storage,
        httpClient: mockHttp,
      );

      await coordinator.hydrateAsset(
        table: 'user_profiles',
        recordId: 'user_101',
        field: profilePhotoField,
        remoteUrl: 'http://cdn.example.com/photos/avatar.png',
      );

      expect(dao.committedPath, equals('assets/user_101.png'));
      expect(storage.storedFiles['assets/user_101.png'], equals([1, 2, 3, 4, 5]));
    });

    test('Resolves relative URLs via AssetRouter before transmitting HTTP GET', () async {
      final router = AssetRouter(baseUrl: Uri.parse('http://images.server.local:8080'));

      final mockHttp = MockClient((request) async {
        expect(
          request.url.toString(),
          equals('http://images.server.local:8080/images/users/user_202/profile.png'),
        );
        return http.Response.bytes(
          Uint8List.fromList([9, 8, 7]),
          200,
          headers: {'content-type': 'image/png'},
        );
      });

      final coordinator = AssetDownloadCoordinator(
        dao: dao,
        storage: storage,
        httpClient: mockHttp,
        router: router,
      );

      await coordinator.hydrateAsset(
        table: 'user_profiles',
        recordId: 'user_202',
        field: profilePhotoField,
        remoteUrl: '/images/users/user_202/profile.png',
      );

      expect(dao.committedPath, equals('assets/user_202.png'));
      expect(storage.storedFiles['assets/user_202.png'], equals([9, 8, 7]));
    });

    test('Evicts superseded previous asset file when path changes', () async {
      dao.currentPath = 'assets/old_avatar.png';
      storage.storedFiles['assets/old_avatar.png'] = [0, 0, 0];

      final mockHttp = MockClient((request) async {
        return http.Response.bytes(
          Uint8List.fromList([42, 42]),
          200,
          headers: {'content-type': 'image/png'},
        );
      });

      final coordinator = AssetDownloadCoordinator(
        dao: dao,
        storage: storage,
        httpClient: mockHttp,
      );

      await coordinator.hydrateAsset(
        table: 'user_profiles',
        recordId: 'user_303',
        field: profilePhotoField,
        remoteUrl: 'http://cdn.example.com/new.png',
      );

      expect(storage.deletedFiles, contains('assets/old_avatar.png'));
    });
  });
}
