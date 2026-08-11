// import 'dart:async';
// import 'package:uuid/uuid.dart';
// import 'dart:typed_data';

// import 'package:protobuf/protobuf.dart' as $pb;
// import '../core/core.dart';
// import '../socket_dto.dart';


// /// Manages active server-streaming sessions over a shared transport layer.
// ///
// /// This class handles the "Watch" pattern (1 Request -> Continuous Stream out).
// /// It sends a single outbound payload and maintains an active controller
// /// to route all continuous incoming server responses matching the session ID.
// class ServerStreamManager {
//   /// Callback used to emit serialized JSON envelopes to the underlying socket transport.
//   final void Function(Uint8List) sendData;

//   /// Registry mapping unique stream correlation IDs to their active response stream controllers.
//   final Map<String, ActiveStream> _activeStreams = {};

//   /// Generator for creating unique correlation IDs per stream session.
//   final Uuid _uuid = const Uuid();

//   /// Creates a [ServerStreamManager] bound to the provided [sendData] callback.
//   ServerStreamManager({required this.sendData});

//   /// Opens a server-streaming session.
//   ///
//   /// Sends a single [requestPayload] wrapped in an envelope with a unique correlation ID
//   /// and target [event].
//   ///
//   /// Returns a broadcast [Stream] containing the real-time server responses.
//   ///
//   /// Lifecycle management:
//   /// - When the returned response stream is canceled by the consumer, a `CLOSE_STREAM`
//   ///   event is sent to the server to stop the push, and local resources are cleaned up.
//   Stream<SocketResponse<T>> watchEvent<T extends $pb.GeneratedMessage>({
//     required String event,
//     required $pb.GeneratedMessage requestPayload,
//     required T responseInstance,
//   }) {
//     final streamId = _uuid.v4();
//     final responseController = StreamController<SocketResponse<T>>.broadcast();

//     // Store controller and targetInstance together
//     _activeStreams[streamId] = ActiveStream(responseController, responseInstance);

//     final request = SocketRequest(
//       id: streamId,
//       event: event,
//       payload: requestPayload,
//     );

//     // 1. Setup the client -> backend direction (One-time push)
//     sendData(request.toBinary());

//     // 2. Setup the client <- backend lifecycle teardown
//     responseController.onCancel = () {
//       _activeStreams.remove(streamId);
//       responseController.close();

//       // Notify backend to teardown stream session
//       final closeRequest = SocketRequest(
//         id: streamId,
//         event: event,
//         payload: CloseStreamActionDTO(), // Replace with your close action DTO
//       );
//       sendData(closeRequest.toBinary());
//     };

//     return responseController.stream;
//   }

//   /// Attempts to route an incoming message to an active stream controller.
//   ///
//   /// Handles incoming binary (`Uint8List`)
//   bool tryHandleMessage<T extends $pb.GeneratedMessage>(
//     String id,
//     Uint8List binaryPayload,
//   ) {
//     final activeStream = _activeStreams[id];

//     if (activeStream == null) return false;

//     return activeStream.handleMessage(binaryPayload);
//   }

//   /// Forcibly closes all active stream sessions and propagates an error.
//   ///
//   /// Typically called during transport failure (e.g., when the socket drops)
//   /// to prevent orphaned streams and memory leaks.
//   void closeAll(String reason) {
//     final streams = _activeStreams.values.toList();
//     _activeStreams.clear();

//     for (final activeStream in streams) {
//       if (!activeStream.controller.isClosed) {
//         activeStream.controller.addError(WebSocketException(reason, statusCode: 503));
//         activeStream.controller.close();
//       }
//     }
//   }
// }
