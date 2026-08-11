import 'dart:typed_data';

import 'package:chihuahua/chihuahua.dart';
import 'package:test/test.dart';

void main() {
  group('UnaryManager', () {
    late List<Uint8List> sentPayloads;
    late UnaryManager unaryManager;

    setUp(() {
      sentPayloads = [];
      unaryManager = UnaryManager(
        sendData: (bytes) => sentPayloads.add(bytes),
        defaultTimeout: const Duration(milliseconds: 200),
      );
    });

    test('sends binary request and completes when matching response arrives',
        () async {
      final requestFuture = unaryManager.request(
        event: 'get_user',
        requestPayload: RawPayloadDTO(),
        responseInstance: RawPayloadDTO(),
      );

      expect(sentPayloads.length, equals(1));

      // Extract generated request ID from emitted binary request frame
      final sentEnvelope = SocketRequestDTO.fromBuffer(sentPayloads.first);
      expect(sentEnvelope.event, equals('get_user'));
      expect(sentEnvelope.id, isNotEmpty);

      // Simulate valid binary response from server
      final successResponse = SocketResponseDTO()
        ..id = sentEnvelope.id
        ..statusCode = 200;

      final handled = unaryManager.tryHandleMessage(
        sentEnvelope.id,
        successResponse.writeToBuffer(),
      );

      expect(handled, isTrue);

      final response = await requestFuture;
      expect(response.isSuccess, isTrue);
    });

    test('throws WebSocketException on request timeout', () async {
      final requestFuture = unaryManager.request(
        event: 'slow_event',
        requestPayload: RawPayloadDTO(),
        responseInstance: RawPayloadDTO(),
        timeout: const Duration(milliseconds: 50),
      );

      expect(
        requestFuture,
        throwsA(
          isA<WebSocketException>()
              .having((e) => e.statusCode, 'statusCode', equals(408))
              .having(
                  (e) => e.message, 'message', contains('Request timed out')),
        ),
      );
    });

    test('throws WebSocketException when server returns unsuccessful status',
        () async {
      final requestFuture = unaryManager.request(
        event: 'fetch_data',
        requestPayload: RawPayloadDTO(),
        responseInstance: RawPayloadDTO(),
      );

      final sentEnvelope = SocketRequestDTO.fromBuffer(sentPayloads.first);

      final failureResponse = SocketResponseDTO()
        ..id = sentEnvelope.id
        ..statusCode = 404
        ..errorMessage = 'Item not found';

      unaryManager.tryHandleMessage(
        sentEnvelope.id,
        failureResponse.writeToBuffer(),
      );

      expect(
        requestFuture,
        throwsA(
          isA<WebSocketException>()
              .having((e) => e.statusCode, 'statusCode', equals(404))
              .having((e) => e.message, 'message', equals('Item not found')),
        ),
      );
    });

    test('tryHandleMessage returns false for unknown correlation IDs', () {
      final dummyResponse = SocketResponseDTO()
        ..id = 'unknown_id'
        ..statusCode = 200;

      final handled = unaryManager.tryHandleMessage(
        'unknown_id',
        dummyResponse.writeToBuffer(),
      );

      expect(handled, isFalse);
    });

    test('failAll completes pending requests with 503 WebSocketException',
        () async {
      final requestFuture = unaryManager.request(
        event: 'long_polling',
        requestPayload: RawPayloadDTO(),
        responseInstance: RawPayloadDTO(),
      );

      unaryManager.failAll('Socket connection dropped');

      expect(
        requestFuture,
        throwsA(
          isA<WebSocketException>()
              .having((e) => e.statusCode, 'statusCode', equals(503))
              .having((e) => e.message, 'message',
                  equals('Socket connection dropped')),
        ),
      );
    });
  });
}
