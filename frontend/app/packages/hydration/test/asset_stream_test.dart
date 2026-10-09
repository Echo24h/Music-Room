import 'dart:async';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:hydration/hydration_internal.dart';
import 'fakes/fake_hydration_database.dart';

void main() {
  late Directory tempDir;
  late LocalAssetStorageRepository storage;
  late FakeHydrationDatabase db;
  late AssetHydrationDao dao;

  const profilePhotoField = TestDatabaseField(
    tableName: 'user_profiles',
    columnName: 'profile_photo',
    weight: PayloadWeight.heavyBlob,
  );

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('asset_stream_test_');
    storage = LocalAssetStorageRepository(tempDir);
    db = FakeHydrationDatabase();
    dao = AssetHydrationDao(db);
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('Streams chunks directly to disk and invokes onProgress callback', () async {
    final chunk1 = List<int>.filled(500, 1);
    final chunk2 = List<int>.filled(500, 2);
    final totalBytes = 1000;

    final mockClient = MockClient.streaming((request, bodyStream) async {
      final controller = StreamController<List<int>>();
      Future(() async {
        controller.add(chunk1);
        await Future.delayed(const Duration(milliseconds: 10));
        controller.add(chunk2);
        await controller.close();
      });

      return http.StreamedResponse(
        controller.stream,
        200,
        contentLength: totalBytes,
        headers: {'content-type': 'image/png'},
      );
    });

    final coordinator = AssetDownloadCoordinator(
      dao: dao,
      storage: storage,
      httpClient: mockClient,
    );

    final progressUpdates = <({int received, int total})>[];

    await coordinator.hydrateAsset(
      table: 'user_profiles',
      recordId: 'user_42',
      field: profilePhotoField,
      remoteUrl: 'https://cdn.example.com/avatars/user_42.png',
      onProgress: (received, total) {
        progressUpdates.add((received: received, total: total));
      },
    );

    expect(progressUpdates.length, greaterThanOrEqualTo(2));
    expect(progressUpdates.last.received, equals(1000));
    expect(progressUpdates.last.total, equals(1000));

    final files = await storage.listAssetFiles(HttpHeaderConstants.defaultSubDir);
    expect(files.length, equals(1));
    expect(files.first.sizeBytes, equals(1000));
    expect(files.first.relativePath, contains('user_42'));

    final tempFiles = tempDir.listSync(recursive: true).where((f) => f.path.endsWith('.tmp'));
    expect(tempFiles, isEmpty);
  });

  test('Cleans up temporary .tmp file if stream errors mid-transfer', () async {
    final mockClient = MockClient.streaming((request, bodyStream) async {
      final controller = StreamController<List<int>>();
      Future(() async {
        controller.add(List<int>.filled(200, 1));
        await Future.delayed(const Duration(milliseconds: 10));
        controller.addError(const SocketException('Connection lost mid-stream'));
        await controller.close();
      });

      return http.StreamedResponse(
        controller.stream,
        200,
        contentLength: 1000,
        headers: {'content-type': 'image/png'},
      );
    });

    final coordinator = AssetDownloadCoordinator(
      dao: dao,
      storage: storage,
      httpClient: mockClient,
    );

    expect(
      () => coordinator.hydrateAsset(
        table: 'user_profiles',
        recordId: 'user_error',
        field: profilePhotoField,
        remoteUrl: 'https://cdn.example.com/avatars/user_error.png',
      ),
      throwsA(isA<SocketException>()),
    );

    await Future.delayed(const Duration(milliseconds: 50));

    final files = tempDir.listSync(recursive: true).whereType<File>();
    expect(files, isEmpty);
  });
}
