import 'dart:async';
import 'dart:typed_data';

import 'package:chihuahua/chihuahua.dart';
import 'package:protobuf/well_known_types/google/protobuf/any.pb.dart' as $any;
import 'package:test/test.dart';

void main() {
  group('SocketRequest', () {
    test('toJson returns correct map structure', () {
      final payload = RawPayloadDTO();
      final request = SocketRequest(
        id: 'req_123',
        event: 'ping_event',
        payload: payload,
      );

      final jsonMap = request.toJson();

      expect(jsonMap['id'], equals('req_123'));
      expect(jsonMap['event'], equals('ping_event'));
      expect(jsonMap['payload'], isNotNull);
    });

    test(
        'toBinary packs payload into Any and serializes to SocketRequestDTO bytes',
        () {
      final payload = RawPayloadDTO();
      final request = SocketRequest(
        id: 'req_456',
        event: 'binary_event',
        payload: payload,
      );

      final bytes = request.toBinary();
      expect(bytes, isA<Uint8List>());

      final deserializedDTO = SocketRequestDTO.fromBuffer(bytes);
      expect(deserializedDTO.id, equals('req_456'));
      expect(deserializedDTO.event, equals('binary_event'));
      expect(deserializedDTO.hasPayload(), isTrue);
      expect(deserializedDTO.payload.canUnpackInto(RawPayloadDTO()), isTrue);
    });
  });

  group('SocketResponse', () {
    test('isSuccess evaluates correct 2xx status codes', () {
      const response200 = SocketResponse<void>(id: '1', statusCode: 200);
      const response204 = SocketResponse<void>(id: '2', statusCode: 204);
      const response400 = SocketResponse<void>(id: '3', statusCode: 400);
      const response500 = SocketResponse<void>(id: '4', statusCode: 500);

      expect(response200.isSuccess, isTrue);
      expect(response204.isSuccess, isTrue);
      expect(response400.isSuccess, isFalse);
      expect(response500.isSuccess, isFalse);
      expect(response400.isFailure, isTrue);
      expect(response400.hasError, isTrue);
    });

    test('fromJson deserializes standard fields correctly', () {
      final json = {
        'id': 'resp_1',
        'status_code': 200,
        'data': {'key': 'value'},
        'error_message': null,
      };

      final response = SocketResponse<Map<String, dynamic>>.fromJson(json);

      expect(response.id, equals('resp_1'));
      expect(response.statusCode, equals(200));
      expect(response.data, equals({'key': 'value'}));
      expect(response.errorMessage, isNull);
    });

    test('fromBinary unpacks Protobuf Any payload into targetInstance', () {
      final targetPayload = RawPayloadDTO();
      final packedPayload = $any.Any.pack(targetPayload);

      final dto = SocketResponseDTO()
        ..id = 'bin_resp_1'
        ..statusCode = 200
        ..data = packedPayload;

      final bytes = dto.writeToBuffer();

      final response = SocketResponse<RawPayloadDTO>.fromBinary(
        bytes,
        targetInstance: RawPayloadDTO(),
      );

      expect(response.id, equals('bin_resp_1'));
      expect(response.statusCode, equals(200));
      expect(response.data, isA<RawPayloadDTO>());
      expect(response.errorMessage, isNull);
    });
  });

  group('ActiveRequest', () {
    test('handleMessage completes future on valid binary payload', () async {
      final completer = Completer<SocketResponse<RawPayloadDTO>>();
      final activeRequest = ActiveRequest<RawPayloadDTO>(
        completer,
        RawPayloadDTO(),
      );

      final dto = SocketResponseDTO()
        ..id = 'req_99'
        ..statusCode = 200;

      final handled = activeRequest.handleMessage(dto.writeToBuffer());

      expect(handled, isTrue);
      final response = await completer.future;
      expect(response.id, equals('req_99'));
      expect(response.statusCode, equals(200));
    });

    test('completeError fails the underlying completer', () async {
      final completer = Completer<SocketResponse<RawPayloadDTO>>();
      final activeRequest = ActiveRequest<RawPayloadDTO>(
        completer,
        RawPayloadDTO(),
      );

      activeRequest.completeError(
        const WebSocketException('Connection failed', statusCode: 503),
      );

      expect(
        completer.future,
        throwsA(
          isA<WebSocketException>()
              .having((e) => e.statusCode, 'statusCode', equals(503))
              .having((e) => e.message, 'message', equals('Connection failed')),
        ),
      );
    });
  });

  group('ActiveStream', () {
    test('handleMessage emits parsed SocketResponse onto controller stream',
        () async {
      final controller = StreamController<SocketResponse<RawPayloadDTO>>();
      final activeStream = ActiveStream<RawPayloadDTO>(
        controller,
        RawPayloadDTO(),
      );

      final eventsFuture = controller.stream.first;

      final dto = SocketResponseDTO()
        ..id = 'stream_1'
        ..statusCode = 200;

      final handled = activeStream.handleMessage(dto.writeToBuffer());

      expect(handled, isTrue);
      final response = await eventsFuture;
      expect(response.id, equals('stream_1'));

      await controller.close();
    });

    test('handleMessage returns false if controller is closed', () async {
      final controller =
          StreamController<SocketResponse<RawPayloadDTO>>.broadcast();

      final activeStream = ActiveStream<RawPayloadDTO>(
        controller,
        RawPayloadDTO(),
      );

      await controller.close();

      final dto = SocketResponseDTO()
        ..id = 'stream_closed'
        ..statusCode = 200;

      final handled = activeStream.handleMessage(dto.writeToBuffer());
      expect(handled, isFalse);
    });

    test(
        'handleMessage returns false if controller is closed (non brodacastable stream)',
        () async {
      final controller = StreamController<SocketResponse<RawPayloadDTO>>();

      final activeStream = ActiveStream<RawPayloadDTO>(
        controller,
        RawPayloadDTO(),
      );

      // Non broadcastable stream can have a single listener.
      // If they don't have a one functions like controller.close()
      // will wait until a listener is subscribed.
      controller.stream.listen(
        (data) => print('Received: $data'),
        onError: (error) => print('Error: $error'),
        onDone: () => print('Stream closed'),
      );

      await controller.close();

      final dto = SocketResponseDTO()
        ..id = 'stream_closed'
        ..statusCode = 200;

      final handled = activeStream.handleMessage(dto.writeToBuffer());
      expect(handled, isFalse);
    });
  });

  group('WebSocketException', () {
    test('toString generates expected formatted error string', () {
      const exception = WebSocketException(
        'Timeout occurred',
        statusCode: 408,
        event: 'get_data',
      );

      expect(
        exception.toString(),
        equals(
            'WebSocketException: Timeout occurred (Event: get_data, Status: 408)'),
      );
    });
  });
}
