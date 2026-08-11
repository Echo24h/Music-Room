import 'dart:async';
import 'dart:typed_data';

import 'package:chihuahua/chihuahua.dart';
import 'package:test/test.dart';
import '../test_logger.dart';



final _log = getTestLogger('DuplexManagerTest');

void main() {
  group('DuplexManager', () {
    late List<Uint8List> sentPayloads;
    late DuplexManager duplexManager;

    setUp(() {
      sentPayloads = [];
      duplexManager = DuplexManager(
        sendData: (bytes) => sentPayloads.add(bytes),
      );
    });

    test('streamSession routes outgoing actions and listens to incoming responses', () async {
      final actionsController = StreamController<RawPayloadDTO>.broadcast();

      _log.info('start test');

      final responseStream = duplexManager.streamSession(
        event: 'chat_session',
        actions: actionsController.stream,
        responseInstance: RawPayloadDTO(),
      );

      // Listen to response stream to activate subscription
      final responseFuture = responseStream.first;

      // Emit outbound client action
      actionsController.add(RawPayloadDTO());
      await Future<void>.delayed(Duration.zero);

      expect(sentPayloads.length, equals(1));

      // Extract generated stream ID from the binary envelope
      final sentEnvelope = SocketRequestDTO.fromBuffer(sentPayloads.first);
      expect(sentEnvelope.event, equals('chat_session'));
      final streamId = sentEnvelope.id;

      // Simulate incoming server push frame matching streamId
      final serverPush = SocketResponseDTO()
        ..id = streamId
        ..statusCode = 200;

      final handled = duplexManager.tryHandleMessage(
        streamId,
        serverPush.writeToBuffer(),
      );

      expect(handled, isTrue);

      final response = await responseFuture;
      expect(response.isSuccess, isTrue);

      await actionsController.close();
    });

    test('sends close request payload when actions stream completes', () async {
      final actionsController = StreamController<RawPayloadDTO>.broadcast();

      final responseStream = duplexManager.streamSession(
        event: 'data_sync',
        actions: actionsController.stream,
        responseInstance: RawPayloadDTO(),
      );

      final subscription = responseStream.listen((_) {});

      // Send action and then close action stream
      actionsController.add(RawPayloadDTO());
      await actionsController.close();
      await Future<void>.delayed(Duration.zero);

      // Should have sent 2 payloads: 1 action + 1 close request
      expect(sentPayloads.length, equals(2));

      final closeEnvelope = SocketRequestDTO.fromBuffer(sentPayloads.last);
      expect(closeEnvelope.event, equals('data_sync'));

      await subscription.cancel();
    });

    test('forwards action stream errors to response stream', () async {
      final actionsController = StreamController<RawPayloadDTO>.broadcast();

      final responseStream = duplexManager.streamSession(
        event: 'error_stream',
        actions: actionsController.stream,
        responseInstance: RawPayloadDTO(),
      );

      final errorCompleter = Completer<Object>();

      responseStream.listen(
        (_) {},
        onError: (e) => errorCompleter.complete(e),
      );

      actionsController.addError(StateError('Action failed'));

      final caughtError = await errorCompleter.future;
      expect(caughtError, isA<StateError>());

      await actionsController.close();
    });

    test('canceling response stream unsubscribes from actions and removes session', () async {
      final actionsController = StreamController<RawPayloadDTO>.broadcast();

      final responseStream = duplexManager.streamSession(
        event: 'cancel_session',
        actions: actionsController.stream,
        responseInstance: RawPayloadDTO(),
      );

      final subscription = responseStream.listen((_) {});

      actionsController.add(RawPayloadDTO());
      await Future<void>.delayed(Duration.zero);

      final sentEnvelope = SocketRequestDTO.fromBuffer(sentPayloads.first);
      final streamId = sentEnvelope.id;

      // Cancel response stream
      await subscription.cancel();

      // Attempt to route message after cancellation
      final dummyResponse = SocketResponseDTO()..id = streamId;
      final handled = duplexManager.tryHandleMessage(
        streamId,
        dummyResponse.writeToBuffer(),
      );

      expect(handled, isFalse);

      await actionsController.close();
    });

    test('closeAll terminates active sessions with a 503 WebSocketException', () async {
      final actionsController1 = StreamController<RawPayloadDTO>.broadcast();
      final actionsController2 = StreamController<RawPayloadDTO>.broadcast();

      final stream1 = duplexManager.streamSession(
        event: 'session_1',
        actions: actionsController1.stream,
        responseInstance: RawPayloadDTO(),
      );

      final stream2 = duplexManager.streamSession(
        event: 'session_2',
        actions: actionsController2.stream,
        responseInstance: RawPayloadDTO(),
      );

      final completer1 = Completer<Object>();
      final completer2 = Completer<Object>();

      stream1.listen((_) {}, onError: (e) => completer1.complete(e));
      stream2.listen((_) {}, onError: (e) => completer2.complete(e));

      duplexManager.closeAll('Network interface disconnected');

      final error1 = await completer1.future;
      final error2 = await completer2.future;

      expect(
        error1,
        isA<WebSocketException>()
            .having((e) => e.statusCode, 'statusCode', equals(503))
            .having((e) => e.message, 'message', equals('Network interface disconnected')),
      );

      expect(
        error2,
        isA<WebSocketException>()
            .having((e) => e.statusCode, 'statusCode', equals(503))
            .having((e) => e.message, 'message', equals('Network interface disconnected')),
      );

      await actionsController1.close();
      await actionsController2.close();
    });
  });
}