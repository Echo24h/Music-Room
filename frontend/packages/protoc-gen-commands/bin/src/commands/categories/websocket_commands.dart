// import 'dart:async';
// import '../commands.dart';
// import 'package:app/core/network/websocket/websocket.dart';
// import 'package:app/core/errors/error_mapper.dart';

// // -----------------------------------------------------------------------------
// // WEBSOCKET COMMANDS
// // -----------------------------------------------------------------------------

// abstract class WebSocketWatchCommand<Req, Res, ClientType>
//     extends RemoteStreamCommand<Req, Res, ClientType> {
//   const WebSocketWatchCommand(super.request);

//   /// Executes the raw stream returning the enveloped [WebsocketResponse].
//   Stream<SocketResponse<Res>> execute(ClientType client, Req request);

//   @override
//   Stream<Res> call(ClientType client) {
//     return _processResponseStream(execute(client, request));
//   }
// }

// abstract class WebSocketSyncCommand<Req, Res, ClientType>
//     extends RemoteSyncCommand<Req, Res, ClientType> {
//   const WebSocketSyncCommand(super.request);

//   /// Executes the bidirectional stream with [WebsocketResponse] envelopes.
//   Stream<SocketResponse<Res>> execute(ClientType client, Stream<Req> actions);

//   @override
//   Stream<Res> call(ClientType client, Stream<Req> actions) {
//     return _processResponseStream(execute(client, actions));
//   }
// }

// /// Transforms a raw [SocketResponse] stream into a clean, typed [Res] domain stream.
// ///
// /// Unpacks the response payload on success and converts server-side or
// /// socket-level errors into domain exceptions using [ErrorMapper].
// Stream<Res> _processResponseStream<Res>(Stream<SocketResponse<Res>> stream) {
//   // Intercept and transform items moving through the raw stream
//   // before they reach any listener
//   return stream.transform(
//     StreamTransformer.fromHandlers(
//       handleData: (response, sink) {
//         // 1. Check if the WebSocket envelope contains an execution error
//         if (response.hasError) {
//           // Translate the status code and message into a domain exception
//           // and pushes that error downstream via sink.addError(...)
//           sink.addError(ErrorMapper.fromServerError(response.statusCode, response.errorMessage, 'websocket'));
//           return;
//         }

//         // 2. Unpack the inner response payload
//         final data = response.data;

//         if (data != null) {
//           // Success Path: Push the pure Res instance downstream
//           sink.add(data);
//         } else {
//           // Unexpected Path: Push an error if no payload was delivered
//           sink.addError(
//             ErrorMapper.from(
//               Exception('SocketResponse received empty data payload.'),
//               StackTrace.current,
//             ),
//           );
//         }
//       },
//       handleError: (error, stackTrace, sink) {
//         // 3. Catch low-level connection, timeout, or socket errors
//         sink.addError(ErrorMapper.from(error, stackTrace));
//       },
//     ),
//   );
// }
