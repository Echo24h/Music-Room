// import 'dart:async';
// import 'dart:convert';
// import 'dart:typed_data';
// import 'package:uuid/uuid.dart';
// import 'package:protobuf/protobuf.dart' as $pb;

// import '../core/core.dart';
// import '../socket_dto.dart';

// /// Manages active bidirectional (duplex) streams over a shared transport layer.
// ///
// /// This class handles the correlation of continuous outgoing client actions
// /// to their corresponding incoming server streams using unique stream IDs.
// /// It acts as the routing layer for multi-message, long-lived sessions.
// class DuplexManager {
//   /// Callback used to emit serialized JSON envelopes to the underlying socket transport.
//   final void Function(Uint8List) sendData;

//   /// Registry mapping unique stream correlation IDs to their active response stream controllers.
//   /// Those are the active bidirectional streams ( managed by this manager )
//   final Map<String, ActiveStream> _activeStreams = {};

//   /// Generator for creating unique correlation IDs per stream session.
//   final Uuid _uuid = const Uuid();

//   /// Creates a [BidirectionalStreamManager] bound to the provided [sendData] callback.
//   DuplexManager({required this.sendData});

//   /// Opens a bidirectional streaming session with the server.
//   ///
//   /// Listens to the provided [actions] stream, serializes each emitted event
//   /// with a unique correlation ID and target [event], and forwards it via [sendData].
//   ///
//   /// Returns a broadcast [Stream] containing the real-time server responses matching this session.
//   ///
//   /// Lifecycle management:
//   /// - When the [actions] stream completes, a `CLOSE_STREAM` event is sent to the server.
//   /// - When the returned response stream is canceled by the consumer, local resources are cleaned up.
//   Stream<SocketResponse<T>> streamSession<T extends $pb.GeneratedMessage>({
//     required String event,
//     required Stream<$pb.GeneratedMessage> actions,
//     required T responseInstance,
//   }) {
//     final streamId = _uuid.v4();
//     final responseController = StreamController<SocketResponse<T>>.broadcast();

//     _activeStreams[streamId] = ActiveStream(responseController, responseInstance);

//     // We setup the client -> backend direction

//     // We add the callback to their triggered event
//     final actionSubscription = actions.listen(
//       (actionPayload) {
//         final request = SocketRequest(
//           id: streamId,
//           event: event,
//           payload: actionPayload,
//         );
//         sendData(request.toBinary());
//       },
//       onError: (error) => responseController.addError(error),
//       onDone: () {
//         final closeRequest = SocketRequest(
//           id: streamId,
//           event: event,
//           payload: CloseStreamActionDTO(),
//         );
//         sendData(closeRequest.toBinary());
//       },
//     );

//     // We setup the client <- backend direction

//     responseController.onCancel = () {
//       actionSubscription.cancel();
//       _activeStreams.remove(streamId);
//       responseController.close();
//     };

//     // We return the client <- backend stream
//     // Meaning we will watch the server events, but sending data using specific methods
//     return responseController.stream;
//   }

//   /// Attempts to route an incoming message to an active stream controller.
//   ///
//   /// Takes the extracted correlation [id] and the full raw [json] payload.
//   /// Returns `true` if the ID matched an active bidirectional stream and was handled,
//   /// or `false` if the ID is unknown to this manager.
//   /// Attempts to route an incoming binary frame to an active stream controller.
//   bool tryHandleMessage(String id, Uint8List binaryPayload) {
//     final activeStream = _activeStreams[id];
//     if (activeStream == null) return false;

//     return activeStream.handleMessage(binaryPayload);
//   }

//   /// Forcibly closes all active stream sessions and propagates an error.
//   ///
//   /// Typically called during transport failure (e.g., when the socket drops)
//   /// to prevent orphaned streams and memory leaks.
//   /// Forcibly closes all active stream sessions and propagates an error.
//   void closeAll(String reason) {
//     final streams = _activeStreams.values.toList();
//     _activeStreams.clear();

//     for (final activeStream in streams) {
//       if (!activeStream.controller.isClosed) {
//         activeStream.controller
//             .addError(WebSocketException(reason, statusCode: 503));
//         activeStream.controller.close();
//       }
//     }
//   }
// }
