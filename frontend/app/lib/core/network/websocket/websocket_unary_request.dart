// import 'dart:async';
// import 'dart:convert';
// import 'package:uuid/uuid.dart';

// import './websocket.dart';

// /// Manages standard request/response (unary) operations over a multiplexed WebSocket connection.
// ///
// /// Converts asynchronous Websocket calls into a familiar [Future]-based interface using unique
// /// correlation IDs and internal [Completer] instances.
// class UnaryRequestManager {
//   /// Callback used to transmit serialized JSON strings over the underlying WebSocket channel.
//   final void Function(String) sendData;

//   /// Default duration to wait for a response before timing out a pending request.
//   final Duration defaultTimeout;

//   /// Active request registry mapping request correlation IDs to their pending response completers.
//   final Map<String, Completer<SocketResponse>> _pendingRequests = {};

//   /// Unique identifier generator for correlation keys.
//   final Uuid _uuid = const Uuid();

//   /// Creates a [UnaryRequestManager] instance bound to a transport [sendData] sink.
//   UnaryRequestManager({
//     required this.sendData,
//     this.defaultTimeout = const Duration(seconds: 15),
//   });

//   /// Sends a single request to the target [route] with a [payload] and awaits its response.
//   ///
//   /// - Generates a unique UUID correlation ID.
//   /// - Registers a pending [Completer].
//   /// - Transmits the JSON envelope over the socket.
//   /// - Waits for the matching response or throws a [WebSocketException] on timeout or failure status.
//   Future<SocketResponse> request(
//       String route, Map<String, dynamic> payload) async {
//     final requestId = _uuid.v4();
//     final completer = Completer<SocketResponse>();

//     // Register the completer in the pending map
//     _pendingRequests[requestId] = completer;

//     // Serialize and emit the request envelope
//     final request =
//         SocketRequest(id: requestId, route: route, payload: payload);
//     sendData(jsonEncode(request.toJson()));

//     try {
//       // Await fulfillment with a guard timeout
//       final response = await completer.future.timeout(defaultTimeout);

//       if (!response.isSuccess) {
//         throw WebSocketException(
//           response.errorMessage ?? 'Unknown server error',
//           statusCode: response.statusCode,
//           route: route,
//         );
//       }
//       return response;
//     } on TimeoutException {
//       _pendingRequests.remove(requestId);
//       throw WebSocketException('Request timed out',
//           route: route, statusCode: 408);
//     } catch (e) {
//       _pendingRequests.remove(requestId);
//       rethrow;
//     }
//   }

//   /// Attempts to handle an incoming message.
//   ///
//   /// Checks if [id] matches an active pending request. If matched, removes the completer,
//   /// fulfills it with a parsed [SocketResponse], and returns `true`. Otherwise returns `false`.
//   bool tryHandleMessage(String id, Map<String, dynamic> json) {
//     if (!_pendingRequests.containsKey(id)) return false;

//     final response = SocketResponse.fromJson(json);
//     final completer = _pendingRequests.remove(id)!;

//     if (!completer.isCompleted) completer.complete(response);
//     return true;
//   }

//   /// Fails all pending request futures with a 503 [WebSocketException].
//   ///
//   /// Executed when the underlying socket drops or closes unexpectedly to prevent hanging futures.
//   void failAll(String reason) {
//     final exceptions = _pendingRequests.values.toList();
//     _pendingRequests.clear();

//     for (final completer in exceptions) {
//       if (!completer.isCompleted) {
//         completer.completeError(WebSocketException(reason, statusCode: 503));
//       }
//     }
//   }
// }
