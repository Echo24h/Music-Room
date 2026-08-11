// import 'package:app/core/commands/command_executor.dart';
// import 'package:app/core/sources/source.dart';
// import 'package:app/core/network/websocket/bidirectional_stream_manager.dart';
// import 'package:app/core/network/websocket/server_stream_manager.dart';
// import 'package:app/core/network/app_network.dart';

// import 'package:app/core/network/websocket/websocket_client.dart';

// // Base WebSocket Source Class
// abstract class StreamWebSocketSource<T> extends DataSource<T>
//     with CommandExecutor<List<T>, ServerStreamManager> {

//   @override
//   final ServerStreamManager client;

//   StreamWebSocketSource(WebSocketClient streamClient) : client = streamClient.server;

// // ---------------------------- Factory ---------------------------------------------------

//   static S create<S extends StreamWebSocketSource>(
//     AppNetwork appNetwork,
//     S Function(ServerStreamManager client) sourceFactory,
//   ) =>
//       sourceFactory(appNetwork.websocketService.client.server);
// }

// // Base WebSocket Source Class
// abstract class DuplexWebSocketSource<T> extends DataSource<T>
//     with CommandExecutor<List<T>, BidirectionalStreamManager> {

//   @override
//   final BidirectionalStreamManager client;

//   DuplexWebSocketSource(WebSocketClient streamClient) : client = streamClient.duplex;

//   static S create<S extends DuplexWebSocketSource>(
//     AppNetwork appNetwork,
//     S Function(BidirectionalStreamManager client) sourceFactory,
//   ) =>
//       sourceFactory(appNetwork.websocketService.client.duplex);
// }