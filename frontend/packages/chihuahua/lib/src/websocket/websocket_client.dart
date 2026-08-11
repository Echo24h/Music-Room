import 'dart:async';
import 'dart:typed_data';

import '../core/core.dart';
import '../socket_dto.dart';
import '../stream/duplex_manager.dart';
import '../stream/simplex_manager.dart';
import '../stream/unary_manager.dart';
import 'websocket_config.dart';
import '../log.dart';

class WebSocketClient {
  /// The underlying physical WebSocket channel transport.
  final WebSocketChannel _channel;

  /// Client configuration options (timeout, logging, endpoint).
  final WebSocketConfig config;

  /// Handles 1-request -> 1-response execution flows.
  late final UnaryManager unary;

  /// Handles 1-request -> continuous-stream-out execution flows (Server Streaming).
  late final SimplexManager simplex;

  /// Handles real-time, two-way streaming (duplex) session management.
  late final DuplexManager duplex;

  /// Main raw binary stream subscription delegating bytes to active managers.
  late final StreamSubscription<dynamic> _streamSubscription;

  /// Broadcast controller for handling unsolicited server-pushed events
  /// that carry no correlation ID.
  final StreamController<SocketResponse> _serverEventsController =
      StreamController<SocketResponse>.broadcast();

  static final _log = createLogger('WebSocketClient');

  WebSocketClient(
    this._channel, {
    WebSocketConfig? config,
  }) : config = config ?? WebSocketConfig.fromEnvironment() {
    _log.info('Initializing WebSocketClient transport');

    unary = UnaryManager(
      sendData: (Uint8List data) => _channel.sink.add(data),
      defaultTimeout: this.config.timeout,
    );

    simplex = SimplexManager(
      sendData: (Uint8List data) => _channel.sink.add(data),
    );

    duplex = DuplexManager(
      sendData: (Uint8List data) => _channel.sink.add(data),
    );

    // Listen to the raw WebSocket stream
    _streamSubscription = _channel.stream.listen(
      _onMessageReceived,
      onError: _onSocketError,
      onDone: dispose,
    );

    _log.fine('WebSocketClient stream subscription attached');
  }

  /// Global events pushed by the server without a correlation ID
  Stream<SocketResponse> get serverEvents => _serverEventsController.stream;

  // ---------------------------------------------------------------------------
  // ROUTING LOGIC
  // ---------------------------------------------------------------------------

  /// Callback called when any event or response sent by the server is received
  void _onMessageReceived(dynamic data) {
    if (data is! Uint8List) {
      _log.warning(
          'Received non-binary frame on WebSocket stream: ${data.runtimeType}');
      return;
    }

    try {
      final envelope = SocketResponseDTO.fromBuffer(data);
      final responseId = envelope.id;

      if (responseId.isNotEmpty) {
        _log.fine('Routing incoming message with correlation ID: $responseId');

        // Attempt to route to Unary Request Manager
        if (unary.tryHandleMessage(responseId, data)) return;

        // Attempt to route to Simplex Stream Manager
        if (simplex.tryHandleMessage(responseId, data)) return;

        // Attempt to route to Duplex Stream Manager
        if (duplex.tryHandleMessage(responseId, data)) return;

        _log.warning('No active manager claimed correlation ID: $responseId');
      } else {
        _log.fine('Received server push message without correlation ID');
      }

      // Fallback: If no correlation ID matched, route to global event listener
      final unhandledResponse = SocketResponse<RawPayloadDTO>.fromBinary(
        data,
        targetInstance: RawPayloadDTO(),
      );
      _serverEventsController.add(unhandledResponse);
    } catch (e, st) {
      _log.warning('Failed to parse incoming binary socket frame', e, st);
    }
  }

  // ---------------------------------------------------------------------------
  // LIFECYCLE & CLEANUP
  // ---------------------------------------------------------------------------

  void _onSocketError(dynamic error) {
    _log.severe('Underlying socket error occurred', error);
    unary.failAll('Underlying socket error occurred');
    simplex.closeAll('Underlying socket error occurred');
    duplex.closeAll('Underlying socket error occurred');
  }

  void dispose() {
    _log.info('Disposing WebSocketClient and releasing resources');

    unary.failAll('Socket connection closed');
    simplex.closeAll('Socket connection closed');
    duplex.closeAll('Socket connection closed');

    _streamSubscription.cancel();
    _serverEventsController.close();
    _channel.sink.close();

    _log.fine('WebSocketClient disposal complete');
  }
}
