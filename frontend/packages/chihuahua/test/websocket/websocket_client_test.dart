import 'dart:async';
import 'dart:typed_data';

import 'package:chihuahua/chihuahua.dart';
import 'package:stream_channel/stream_channel.dart';
import 'package:test/test.dart';

/// A mock WebSocketChannel for testing without network dependencies.
class FakeWebSocketChannel extends StreamChannelMixin<dynamic>
    implements WebSocketChannel {
  final StreamController<dynamic> _inputStreamController =
      StreamController<dynamic>();
  final StreamController<dynamic> _outputStreamController =
      StreamController<dynamic>();

  @override
  Stream<dynamic> get stream => _inputStreamController.stream;

  @override
  WebSocketSink get sink => _FakeWebSocketSink(_outputStreamController.sink);

  /// Emits incoming binary data as if coming from the server.
  void emitFromServer(Uint8List data) {
    _inputStreamController.add(data);
  }

  /// Simulates an underlying socket error.
  void emitErrorFromServer(Object error) {
    _inputStreamController.addError(error);
  }

  /// Stream of data sent from the client to the server.
  Stream<dynamic> get sentData => _outputStreamController.stream;

  @override
  String? get protocol => null;

  @override
  int? get closeCode => null;

  @override
  String? get closeReason => null;

  @override
  Future<void> get ready => Future.value();
}

class _FakeWebSocketSink implements WebSocketSink {
  final StreamSink<dynamic> _sink;

  _FakeWebSocketSink(this._sink);

  @override
  void add(dynamic data) => _sink.add(data);

  @override
  void addError(Object error, [StackTrace? stackTrace]) =>
      _sink.addError(error, stackTrace);

  @override
  Future<void> addStream(Stream<dynamic> stream) => _sink.addStream(stream);

  @override
  Future<void> close([int? closeCode, String? closeReason]) => _sink.close();

  @override
  Future<void> get done => _sink.done;
}

void main() {
  group('WebSocketClient', () {
    late FakeWebSocketChannel fakeChannel;
    late WebSocketConfig config;
    late WebSocketClient client;

    setUp(() {
      fakeChannel = FakeWebSocketChannel();
      config = const WebSocketConfig(
        url: 'ws://localhost:8080/ws',
        timeout: Duration(seconds: 5),
        enableLogging: false,
      );
      client = WebSocketClient(fakeChannel, config: config);
    });

    tearDown(() {
      client.dispose();
    });

    test('initializes sub-managers with configured timeout', () {
      expect(client.config.timeout, equals(const Duration(seconds: 5)));
      expect(client.unary, isNotNull);
      expect(client.simplex, isNotNull);
      expect(client.duplex, isNotNull);
    });

    test(
        'routes unhandled payloads with empty ID to serverEvents broadcast stream',
        () async {
      final expectation = expectLater(
        client.serverEvents,
        emits(isA<SocketResponse>()),
      );

      // Construct binary payload with no correlation ID
      final unhandledResponse = SocketResponseDTO()..event = 'system_notice';
      fakeChannel.emitFromServer(unhandledResponse.writeToBuffer());

      await expectation;
    });

    test('ignores non-Uint8List frames safely without throwing', () async {
      var eventEmitted = false;
      client.serverEvents.listen((_) => eventEmitted = true);

      // Send a plain string frame (ignored by binary guard, logs warning)
      fakeChannel._inputStreamController.add('text payload');

      await Future<void>.delayed(Duration.zero);
      expect(eventEmitted, isFalse);
    });

    test('fails all active pending requests and streams on socket error',
        () async {
      // Create a pending request
      final requestFuture = client.unary.request(
        event: 'ping',
        requestPayload: RawPayloadDTO(),
        responseInstance: RawPayloadDTO(),
      );

      // Trigger socket error
      fakeChannel.emitErrorFromServer('Socket dropped unexpectedly');

      expect(
        requestFuture,
        throwsA(
          isA<WebSocketException>().having(
            (e) => e.statusCode,
            'statusCode',
            equals(503),
          ),
        ),
      );
    });

    test('cleans up resources on dispose', () async {
      final requestFuture = client.unary.request(
        event: 'ping',
        requestPayload: RawPayloadDTO(),
        responseInstance: RawPayloadDTO(),
      );

      client.dispose();

      expect(
        requestFuture,
        throwsA(
          isA<WebSocketException>().having(
            (e) => e.message,
            'message',
            contains('Socket connection closed'),
          ),
        ),
      );
    });
  });
}
