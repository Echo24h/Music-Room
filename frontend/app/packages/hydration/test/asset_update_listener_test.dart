import 'dart:async';
import 'package:chihuahua/chihuahua.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hydration/hydration_internal.dart';
import 'fakes/fake_hydration_database.dart';

class MockDownloadCoordinator implements IAssetDownloadCoordinator {
  final List<({String table, String recordId, DatabaseField field, String remoteUrl})>
      hydratedCalls = [];

  @override
  Future<void> hydrateAsset({
    required String table,
    required String recordId,
    required DatabaseField field,
    required String remoteUrl,
    String subDirectory = 'assets',
    AssetDownloadProgress? onProgress,
  }) async {
    hydratedCalls.add((
      table: table,
      recordId: recordId,
      field: field,
      remoteUrl: remoteUrl,
    ));
  }
}

void main() {
  group('AssetEventListener with Chihuahua Events', () {
    late StreamController<ServerEvent> serverEventsController;
    late MockDownloadCoordinator downloadCoordinator;

    const profilePhotoField = TestDatabaseField(
      tableName: 'user_profiles',
      columnName: 'profile_photo',
      weight: PayloadWeight.heavyBlob,
    );

    const avatarImageField = TestDatabaseField(
      tableName: 'artists',
      columnName: 'avatar_image',
      weight: PayloadWeight.heavyBlob,
    );

    setUp(() {
      ChihuahuaAssetEventParser.defaultFieldResolver = (table, fieldName) {
        if (table == 'user_profiles' && fieldName == 'profile_photo') return profilePhotoField;
        if (table == 'artists' && fieldName == 'avatar_image') return avatarImageField;
        return null;
      };
      serverEventsController = StreamController<ServerEvent>.broadcast();
      downloadCoordinator = MockDownloadCoordinator();
    });

    tearDown(() async {
      await serverEventsController.close();
      ChihuahuaAssetEventParser.defaultFieldResolver = null;
    });

    test('Triggers onAssetUpdate when friend profile photo updated event arrives', () async {
      AssetUpdateNotification? capturedNotification;
      final completer = Completer<void>();

      final listener = AssetEventListener(
        downloadCoordinator: downloadCoordinator,
        onAssetUpdate: (notification) async {
          capturedNotification = notification;
          if (!completer.isCompleted) completer.complete();
        },
      );

      listener.startListening(serverEventsController.stream);

      // Simulate Chihuahua ServerEvent pushed from server (e.g. friend changed profile photo)
      final event = ServerEvent(
        aggregateId: 'friend_user_42',
        demuxEvent: 'user.profile_photo.updated',
        headers: ResponseHeadersStorage(
          event: 'user.profile_photo.updated',
          actorUserId: 'friend_user_42',
          customHeaders: {
            'table': 'user_profiles',
            'record_id': 'friend_user_42',
            'field': 'profile_photo',
            'image_url': 'http://cdn.example.com/friends/42/avatar_v2.png',
          },
        ),
      );

      serverEventsController.add(event);
      await completer.future;

      // Verify notification details
      expect(capturedNotification, isNotNull);
      expect(capturedNotification!.table, equals('user_profiles'));
      expect(capturedNotification!.recordId, equals('friend_user_42'));
      expect(capturedNotification!.field, equals(profilePhotoField));
      expect(
        capturedNotification!.remoteUrl,
        equals('http://cdn.example.com/friends/42/avatar_v2.png'),
      );

      // Verify that downloadCoordinator.hydrateAsset was automatically triggered
      expect(downloadCoordinator.hydratedCalls.length, equals(1));
      final call = downloadCoordinator.hydratedCalls.first;
      expect(call.table, equals('user_profiles'));
      expect(call.recordId, equals('friend_user_42'));
      expect(call.field, equals(profilePhotoField));
      expect(call.remoteUrl, equals('http://cdn.example.com/friends/42/avatar_v2.png'));

      await listener.dispose();
    });

    test('Throws FormatException if required headers are missing, and parses when present', () async {
      const parser = ChihuahuaAssetEventParser();

      // Event missing table header
      final missingHeadersEvent = ServerEvent(
        aggregateId: 'friend_bob',
        demuxEvent: 'friend.profile_photo.updated',
        headers: ResponseHeadersStorage(
          event: 'friend.profile_photo.updated',
          actorUserId: 'friend_bob',
          customHeaders: {
            'image_url': 'http://cdn.example.com/bob_new.png',
          },
        ),
      );

      // Must strictly throw FormatException instead of guessing
      expect(() => parser.parse(missingHeadersEvent), throwsA(isA<FormatException>()));

      // When explicit headers are provided, it parses successfully
      final validEvent = ServerEvent(
        aggregateId: 'friend_bob',
        demuxEvent: 'user.profile_photo.updated',
        headers: ResponseHeadersStorage(
          event: 'user.profile_photo.updated',
          actorUserId: 'friend_bob',
          customHeaders: {
            'table': 'user_profiles',
            'record_id': 'friend_bob',
            'field': 'profile_photo',
            'image_url': 'http://cdn.example.com/bob_new.png',
          },
        ),
      );

      final parsed = parser.parse(validEvent);
      expect(parsed, isNotNull);
      expect(parsed!.table, equals('user_profiles'));
      expect(parsed.recordId, equals('friend_bob'));
      expect(parsed.field, equals(profilePhotoField));
      expect(parsed.remoteUrl, equals('http://cdn.example.com/bob_new.png'));
    });

    test('Emits notifications onto onAssetUpdateStream', () async {
      final listener = AssetEventListener();
      listener.startListening(serverEventsController.stream);

      final streamEvents = <AssetUpdateNotification>[];
      final sub = listener.onAssetUpdateStream.listen(streamEvents.add);

      final event = ServerEvent(
        aggregateId: 'artist_queen',
        demuxEvent: 'asset.updated',
        headers: ResponseHeadersStorage(
          event: 'asset.updated',
          actorUserId: 'artist_queen',
          customHeaders: {
            'table': 'artists',
            'record_id': 'artist_queen',
            'field': 'avatar_image',
            'image_url': 'http://images.server.com/queen.jpg',
          },
        ),
      );

      serverEventsController.add(event);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(streamEvents.length, equals(1));
      expect(streamEvents.first.table, equals('artists'));
      expect(streamEvents.first.recordId, equals('artist_queen'));
      expect(streamEvents.first.field, equals(avatarImageField));

      await sub.cancel();
      await listener.dispose();
    });
  });
}
