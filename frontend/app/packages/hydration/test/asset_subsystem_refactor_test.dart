import 'dart:async';
import 'dart:io';

import 'package:chihuahua/chihuahua.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:hydration/hydration_internal.dart';

import 'fakes/fake_hydration_database.dart';

class MockAssetStorage implements IAssetStorageRepository {
  final Map<String, List<int>> storage = {};

  @override
  Future<({String contentHash, String relativePath})> saveAssetBytes({
    required String subDirectory,
    required String recordId,
    required List<int> bytes,
    String? contentType,
    String? urlPath,
  }) async {
    final path = '$subDirectory/${recordId}_test.bin';
    storage[path] = bytes;
    return (relativePath: path, contentHash: 'hash_${bytes.length}');
  }

  @override
  Future<({String contentHash, String relativePath})> saveAssetStream({
    required String subDirectory,
    required String recordId,
    required Stream<List<int>> byteStream,
    int? contentLength,
    String? contentType,
    String? urlPath,
    AssetDownloadProgress? onProgress,
  }) async {
    final bytes = await byteStream.expand((chunk) => chunk).toList();
    final path = '$subDirectory/${recordId}_test.bin';
    storage[path] = bytes;
    return (relativePath: path, contentHash: 'hash_${bytes.length}');
  }

  @override
  Future<void> deleteAsset(String relativePath) async {
    storage.remove(relativePath);
  }

  @override
  String getAbsolutePath(String relativePath) => '/tmp/$relativePath';

  @override
  Future<void> touchAsset(String relativePath) async {}

  @override
  Future<List<({DateTime lastModified, String relativePath, int sizeBytes})>> listAssetFiles(
    String subDirectory,
  ) async {
    return storage.entries
        .map((e) => (
              relativePath: e.key,
              sizeBytes: e.value.length,
              lastModified: DateTime.now(),
            ))
        .toList();
  }
}

class MockAssetDao implements IAssetHydrationDao {
  final Map<String, String> localPaths = {};

  @override
  Future<void> commitAssetHydration({
    required String table,
    required String recordId,
    required DatabaseField field,
    required String relativePath,
  }) async {
    localPaths['$table:$recordId:${field.columnName}'] = relativePath;
  }

  @override
  Future<String?> fetchCurrentLocalPath({
    required String table,
    required String recordId,
    required DatabaseField field,
  }) async {
    return localPaths['$table:$recordId:${field.columnName}'];
  }

  @override
  Future<void> markQueueCompleted({
    required String table,
    required String recordId,
    required String fieldName,
  }) async {}

  @override
  Future<void> clearAssetPointer({required String relativePath}) async {}

  @override
  Future<Set<String>> fetchAllActiveAssetPaths() async => localPaths.values.toSet();
}

class ControlledCoordinator implements IAssetDownloadCoordinator {
  int callCount = 0;
  int currentActive = 0;
  int peakActive = 0;
  bool shouldThrow = false;
  Duration delay = Duration.zero;

  @override
  Future<void> hydrateAsset({
    required String table,
    required String recordId,
    required DatabaseField field,
    required String remoteUrl,
    String subDirectory = 'assets',
    AssetDownloadProgress? onProgress,
  }) async {
    callCount++;
    currentActive++;
    if (currentActive > peakActive) {
      peakActive = currentActive;
    }

    try {
      if (delay > Duration.zero) {
        await Future<void>.delayed(delay);
      }
      if (shouldThrow) {
        throw const SocketException('Network timeout while downloading binary');
      }
    } finally {
      currentActive--;
    }
  }
}

class TestLogger implements HydrationLogger {
  final List<String> logs = [];

  @override
  void log(String context, String message, {HydrationLogLevel level = HydrationLogLevel.info, Map<String, dynamic>? metadata}) {
    logs.add('[$context] ${level.name}: $message');
  }

  @override
  void info(String context, String message, [Map<String, dynamic>? metadata]) =>
      log(context, message, level: HydrationLogLevel.info, metadata: metadata);

  @override
  void success(String context, String message, [Map<String, dynamic>? metadata]) =>
      log(context, message, level: HydrationLogLevel.success, metadata: metadata);

  @override
  void warning(String context, String message, [Map<String, dynamic>? metadata]) =>
      log(context, message, level: HydrationLogLevel.warning, metadata: metadata);

  @override
  void error(String context, String message, [Map<String, dynamic>? metadata]) =>
      log(context, message, level: HydrationLogLevel.error, metadata: metadata);
}

void main() {
  const profilePhotoField = TestDatabaseField(
    tableName: 'user_profiles',
    columnName: 'profile_photo',
    weight: PayloadWeight.heavyBlob,
  );

  group('ChihuahuaAssetEventParser', () {
    setUp(() {
      ChihuahuaAssetEventParser.defaultFieldResolver = (table, fieldName) {
        if (table == 'user_profiles' && fieldName == 'profile_photo') return profilePhotoField;
        return null;
      };
    });

    tearDown(() {
      ChihuahuaAssetEventParser.defaultFieldResolver = null;
    });

    const parser = ChihuahuaAssetEventParser();

    test('parses valid ServerEvent into typed AssetUpdateNotification', () {
      final event = ServerEvent(
        aggregateId: 'user_123',
        demuxEvent: 'user.profile_photo.updated',
        headers: ResponseHeadersStorage(
          customHeaders: {
            'table': 'user_profiles',
            'record_id': 'user_123',
            'field': 'profile_photo',
            'image_url': 'http://cdn.example.com/avatar123.jpg',
            'sub_directory': 'avatars',
          },
        ),
      );

      final notification = parser.parse(event);
      expect(notification, isNotNull);
      expect(notification!.table, equals('user_profiles'));
      expect(notification.recordId, equals('user_123'));
      expect(notification.field, equals(profilePhotoField));
      expect(notification.remoteUrl, equals('http://cdn.example.com/avatar123.jpg'));
      expect(notification.subDirectory, equals('avatars'));
    });

    test('strictly rejects event with unknown table or missing fields by throwing FormatException', () {
      final invalidTableEvent = ServerEvent(
        aggregateId: 'xyz_123',
        demuxEvent: 'custom.event',
        headers: ResponseHeadersStorage(
          customHeaders: {
            'table': 'unknown_table',
            'record_id': 'xyz_123',
            'field': 'some_field',
            'image_url': 'http://cdn.example.com/photo.jpg',
          },
        ),
      );
      expect(() => parser.parse(invalidTableEvent), throwsA(isA<FormatException>()));

      final missingUrlEvent = ServerEvent(
        aggregateId: 'user_123',
        demuxEvent: 'user.profile_photo.updated',
        headers: ResponseHeadersStorage(
          customHeaders: {
            'table': 'user_profiles',
            'record_id': 'user_123',
            'field': 'profile_photo',
          },
        ),
      );
      expect(() => parser.parse(missingUrlEvent), throwsA(isA<FormatException>()));
    });
  });

  group('AssetEventListener Queue Fallback on Network Error', () {
    late FakeHydrationDatabase db;
    late ControlledCoordinator coordinator;
    late TestLogger logger;

    setUp(() {
      db = FakeHydrationDatabase();
      db.registerTable('user_profiles', [profilePhotoField]);
      coordinator = ControlledCoordinator();
      logger = TestLogger();
    });

    test('enqueues task to hydration_queue when coordinator download throws network error', () async {
      coordinator.shouldThrow = true;

      final listener = AssetEventListener(
        downloadCoordinator: coordinator,
        db: db,
        logger: logger,
      );

      const notification = AssetUpdateNotification(
        table: 'user_profiles',
        recordId: 'user_fallback_1',
        field: profilePhotoField,
        remoteUrl: 'http://cdn.example.com/fallback_avatar.png',
      );

      // Trigger update
      await listener.onAssetUpdate(notification);

      // Verify coordinator was invoked once
      expect(coordinator.callCount, equals(1));

      // Verify task was enqueued into hydration_queue
      final queuedList = await db.fetchPendingQueueBatch(limit: 10);
      final queued = queuedList.firstWhere((t) => t.recordId == 'user_fallback_1');

      expect(queued.targetTable, equals('user_profiles'));
      expect(queued.fieldName, equals('profile_photo'));
      expect(queued.remoteUrl, equals('http://cdn.example.com/fallback_avatar.png'));
      expect(queued.weight, equals(PayloadWeight.heavyBlob));
      expect(queued.status, equals(HydrationStatus.pending));

      // Verify logger logged warning and fallback
      expect(logger.logs.any((l) => l.contains('Direct asset download failed')), isTrue);
      expect(logger.logs.any((l) => l.contains('Enqueued failed asset')), isTrue);
    });
  });

  group('AssetDownloadCoordinator Deduplication & Concurrency Throttling', () {
    late MockAssetStorage storage;
    late MockAssetDao dao;
    late TestLogger logger;

    setUp(() {
      storage = MockAssetStorage();
      dao = MockAssetDao();
      logger = TestLogger();
    });

    test('deduplicates simultaneous in-flight requests for the exact same asset', () async {
      final mockClient = TrackingHttpClient(delay: const Duration(milliseconds: 50));
      final coordinator = AssetDownloadCoordinator(
        dao: dao,
        storage: storage,
        httpClient: mockClient,
        logger: logger,
      );

      // Launch 3 simultaneous calls for the same target asset
      final futures = [
        coordinator.hydrateAsset(
          table: 'user_profiles',
          recordId: 'user_1',
          field: profilePhotoField,
          remoteUrl: 'http://cdn.example.com/avatar.jpg',
        ),
        coordinator.hydrateAsset(
          table: 'user_profiles',
          recordId: 'user_1',
          field: profilePhotoField,
          remoteUrl: 'http://cdn.example.com/avatar.jpg',
        ),
        coordinator.hydrateAsset(
          table: 'user_profiles',
          recordId: 'user_1',
          field: profilePhotoField,
          remoteUrl: 'http://cdn.example.com/avatar.jpg',
        ),
      ];

      await Future.wait(futures);

      // Even though 3 requests were made concurrently, only 1 HTTP request should have fired
      expect(mockClient.requestCount, equals(1));
      expect(logger.logs.any((l) => l.contains('Deduplication: Joining in-flight download')), isTrue);
    });

    test('throttles peak concurrent downloads to maxConcurrentDownloads', () async {
      final mockClient = TrackingHttpClient(delay: const Duration(milliseconds: 30));
      final coordinator = AssetDownloadCoordinator(
        dao: dao,
        storage: storage,
        httpClient: mockClient,
        logger: logger,
        maxConcurrentDownloads: 2,
      );

      // Launch 5 different downloads concurrently
      final futures = List.generate(5, (index) {
        return coordinator.hydrateAsset(
          table: 'user_profiles',
          recordId: 'user_$index',
          field: profilePhotoField,
          remoteUrl: 'http://cdn.example.com/avatar_$index.jpg',
        );
      });

      await Future.wait(futures);

      // All 5 downloads must complete
      expect(mockClient.requestCount, equals(5));
      // But peak concurrency must never have exceeded maxConcurrentDownloads (2)
      expect(mockClient.peakActive, lessThanOrEqualTo(2));
    });
  });
}

class TrackingHttpClient extends http.BaseClient {
  int requestCount = 0;
  int currentActive = 0;
  int peakActive = 0;
  final Duration delay;

  TrackingHttpClient({this.delay = Duration.zero});

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requestCount++;
    currentActive++;
    if (currentActive > peakActive) {
      peakActive = currentActive;
    }
    try {
      if (delay > Duration.zero) {
        await Future<void>.delayed(delay);
      }
      final body = [1, 2, 3, 4];
      return http.StreamedResponse(
        Stream.value(body),
        200,
        contentLength: body.length,
        headers: {'content-type': 'image/jpeg'},
      );
    } finally {
      currentActive--;
    }
  }
}
