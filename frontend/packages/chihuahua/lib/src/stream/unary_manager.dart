import 'dart:async';
import 'dart:typed_data';
import 'package:protobuf/protobuf.dart' as $pb;
import 'package:uuid/uuid.dart';

import '../core/core.dart';

/// Manages standard request/response (unary) operations over a multiplexed WebSocket connection.
class UnaryManager {
  /// Callback used to emit serialized binary envelopes to the underlying socket transport.
  final void Function(Uint8List) sendData;

  /// Default duration to wait for a response before timing out a pending request.
  final Duration defaultTimeout;

  /// Active request registry mapping correlation IDs to their pending request contracts.
  final Map<String, ActiveRequest<dynamic>> _pendingRequests = {};

  /// Unique identifier generator for correlation keys.
  final Uuid _uuid = const Uuid();

  /// Creates a [UnaryRequestManager] bound to the provided [sendData] sink.
  UnaryManager({
    required this.sendData,
    this.defaultTimeout = const Duration(seconds: 15),
  });

  /// Sends a single [requestPayload] to the target [event] and awaits its strongly-typed response.
  Future<SocketResponse<T>> request<T extends $pb.GeneratedMessage>({
    required String event,
    required $pb.GeneratedMessage requestPayload,
    required T responseInstance,
    Duration? timeout,
  }) async {
    final requestId = _uuid.v4();
    final completer = Completer<SocketResponse<T>>();

    _pendingRequests[requestId] = ActiveRequest<T>(
      completer,
      responseInstance,
    );

    try {
      final request = SocketRequest(
        id: requestId,
        event: event,
        payload: requestPayload,
      );

      sendData(request.toBinary());

      final response = await completer.future.timeout(
        timeout ?? defaultTimeout,
      );

      if (!response.isSuccess) {
        throw WebSocketException(
          response.errorMessage ?? 'Unknown server error',
          statusCode: response.statusCode,
          event: event,
        );
      }

      return response;
    } on TimeoutException {
      throw WebSocketException(
        'Request timed out',
        event: event,
        statusCode: 408,
      );
    } finally {
      _pendingRequests.remove(requestId);
    }
  }

  /// Attempts to route an incoming binary message to an active pending request completer.
  bool tryHandleMessage(String id, Uint8List binaryPayload) {
    final activeRequest = _pendingRequests.remove(id);
    if (activeRequest == null) return false;

    return activeRequest.handleMessage(binaryPayload);
  }

  /// Fails all pending request futures with a 503 [WebSocketException].
  void failAll(String reason) {
    final pending = _pendingRequests.values.toList();
    _pendingRequests.clear();

    for (final activeRequest in pending) {
      activeRequest.completeError(
        WebSocketException(reason, statusCode: 503),
      );
    }
  }
}