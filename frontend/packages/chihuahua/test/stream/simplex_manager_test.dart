import 'dart:async';
import 'dart:typed_data';

import 'package:chihuahua/chihuahua.dart';
import 'package:test/test.dart';

void main() {
  group('SimplexManager', () {
    late List<Uint8List> sentPayloads;
    late SimplexManager simplexManager;

    setUp(() {
      sentPayloads = [];
      simplexManager = SimplexManager(
        sendData: (bytes) => sentPayloads.add(bytes),
      );
    });

    test('watchEvent sends binary request and streams incoming messages', () async {
      final responseStream = simplexManager.watchEvent(
        event: 'watch_user_status',
        requestPayload: RawPayloadDTO(),
        responseInstance: RawPayloadDTO(),
      );

      expect(sentPayloads.length, equals(1));

      // Extract generated request ID from emitted request payload
      final sentEnvelope = SocketRequestDTO.fromBuffer(sentPayloads.first);
      expect(sentEnvelope.event, equals('watch_user_status'));
      expect(sentEnvelope.id, isNotEmpty);

      final streamId = sentEnvelope.id;

      // Expect two events on the response stream
      final eventsFuture = responseStream.take(2).toList();

      // Simulate incoming server push events matching streamId
      final firstServerPush = SocketResponseDTO()
        ..id = streamId
        ..statusCode = 200;

      final secondServerPush = SocketResponseDTO()
        ..id = streamId
        ..statusCode = 200;

      final handledFirst = simplexManager.tryHandleMessage(
        streamId,
        firstServerPush.writeToBuffer(),
      );
      final handledSecond = simplexManager.tryHandleMessage(
        streamId,
        secondServerPush.writeToBuffer(),
      );

      expect(handledFirst, isTrue);
      expect(handledSecond, isTrue);

      final results = await eventsFuture;
      expect(results.length, equals(2));
      expect(results.first.isSuccess, isTrue);
    });

    test('canceling response stream removes controller and sends close action payload', () async {
      final responseStream = simplexManager.watchEvent(
        event: 'track_location',
        requestPayload: RawPayloadDTO(),
        responseInstance: RawPayloadDTO(),
      );

      final initialSentCount = sentPayloads.length;
      expect(initialSentCount, equals(1));

      final sentEnvelope = SocketRequestDTO.fromBuffer(sentPayloads.first);
      final streamId = sentEnvelope.id;

      // Subscribe and cancel subscription immediately
      final subscription = responseStream.listen((_) {});
      await subscription.cancel();

      // Verify teardown close frame was sent to backend
      expect(sentPayloads.length, equals(2));
      final closeEnvelope = SocketRequestDTO.fromBuffer(sentPayloads.last);
      expect(closeEnvelope.id, equals(streamId));
      expect(closeEnvelope.event, equals('track_location'));

      // Verify streamId is removed from active streams map
      final dummyResponse = SocketResponseDTO()..id = streamId;
      final handledAfterCancel = simplexManager.tryHandleMessage(
        streamId,
        dummyResponse.writeToBuffer(),
      );

      expect(handledAfterCancel, isFalse);
    });

    test('tryHandleMessage returns false for unregistered stream IDs', () {
      final unhandledResponse = SocketResponseDTO()..id = 'unregistered_id';

      final handled = simplexManager.tryHandleMessage(
        'unregistered_id',
        unhandledResponse.writeToBuffer(),
      );

      expect(handled, isFalse);
    });

    test('closeAll closes all active stream controllers with a 503 error', () async {
      final stream1 = simplexManager.watchEvent(
        event: 'stream_1',
        requestPayload: RawPayloadDTO(),
        responseInstance: RawPayloadDTO(),
      );

      final stream2 = simplexManager.watchEvent(
        event: 'stream_2',
        requestPayload: RawPayloadDTO(),
        responseInstance: RawPayloadDTO(),
      );

      final completer1 = Completer<Object?>();
      final completer2 = Completer<Object?>();

      stream1.listen(
        (_) {},
        onError: (e) => completer1.complete(e),
      );

      stream2.listen(
        (_) {},
        onError: (e) => completer2.complete(e),
      );

      simplexManager.closeAll('Connection reset by peer');

      final error1 = await completer1.future;
      final error2 = await completer2.future;

      expect(
        error1,
        isA<WebSocketException>()
            .having((e) => e.statusCode, 'statusCode', equals(503))
            .having((e) => e.message, 'message', equals('Connection reset by peer')),
      );

      expect(
        error2,
        isA<WebSocketException>()
            .having((e) => e.statusCode, 'statusCode', equals(503))
            .having((e) => e.message, 'message', equals('Connection reset by peer')),
      );
    });
  });
}