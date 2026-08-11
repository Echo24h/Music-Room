/// Exception thrown when a WebSocket RPC call fails due to a network error,
/// request timeout, or non-2xx server status code.
class WebSocketException implements Exception {
  /// Explanatory message detailing the reason for failure.
  final String message;

  /// HTTP-style status code associated with the error, if applicable.
  final int? statusCode;

  /// The event type targeted when the error occurred.
  final String? event;

  /// Creates a [WebSocketException] with an optional [statusCode] and target [event].
  const WebSocketException(this.message, {this.statusCode, this.event});

  @override
  String toString() => 'WebSocketException: $message (Event: $event, Status: $statusCode)';
}
