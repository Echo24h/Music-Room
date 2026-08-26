// import 'package:app/core/network/websocket/bidirectional_stream_manager.dart';
// import 'package:app/core/network/websocket/server_stream_manager.dart';
// import 'package:app/gen/api.dart';
// import 'package:app/core/commands/categories/http_commands.dart';

// import 'package:app/core/commands/categories/websocket_commands.dart';
// import 'package:app/core/network/websocket/websocket.dart';

// // Conditionally imported alongside `grpc_commands.dart`.
// //
// // Ensures web-specific commands are executed only when running on web browser platforms
// // (e.g., Chrome, Safari, Firefox).

// // =============================================================================
// // FETCH COMMANDS
// // Ask for specific information and wait for a single answer back.
// // =============================================================================

// /// Base command for fetching song information.
// abstract class SongCallCommand<Req, Res> extends HttpCallCommand<Req, Res, MusicServiceApi> {
//   /// Creates a [SongCallCommand] with the provided [request].
//   const SongCallCommand(super.request);
// }

// /// Asks the server for details about a single song.
// class GetSongCommand extends SongCallCommand<GetSongRequest, V1GetSongResponse> {
//   const GetSongCommand(super.request);

//   @override
//   Future<V1GetSongResponse?> execute(MusicServiceApi client, GetSongRequest request) =>
//       client.musicServiceGetSong(request.id);
// }

// /// Asks the server for a list of songs.
// class GetSongsCommand extends SongCallCommand<GetSongsRequest, V1GetSongsResponse> {
//   const GetSongsCommand(super.request);

//   @override
//   Future<V1GetSongsResponse?> execute(MusicServiceApi client, GetSongsRequest request) =>
//       client.musicServiceGetSongs(request.playlistId);
// }


// /// Asks the server for detailed information about a single song.
// class GetSongDetailCommand
//     extends SongCallCommand<GetSongDetailRequest, V1GetSongDetailResponse> {
//   const GetSongDetailCommand(super.request);

//   @override
//   Future<V1GetSongDetailResponse?> execute(
//     MusicServiceApi client,
//     GetSongDetailRequest request,
//   ) =>
//       client.musicServiceGetSongDetail(request.id);
// }

// // =============================================================================
// // WATCH COMMANDS
// // Listen for continuous updates sent by the server whenever data changes.
// // =============================================================================

// /// Base command for receiving live song updates from the server.
// abstract class SongWatchCommand<Req, Res>
//     extends WebSocketWatchCommand<Req, Res, ServerStreamManager> {
//   /// Creates a [SongWatchCommand] with the subscription [request].
//   const SongWatchCommand(super.request);
// }

// /// Specialized command for watching songs in real-time.
// class WatchSongsCommand extends SongWatchCommand<WatchSongsRequest, WatchSongsResponse> {
//   const WatchSongsCommand(super.request);

//   @override
//   Stream<SocketResponse<WatchSongsResponse>> execute(
//     ServerStreamManager client,
//     WatchSongsRequest request,
//   ) {
//     final rawStream = client.watchEvent(
//       event: getWebsocketEvent(request: request),
//       requestPayload: request,
//       responseInstance: WatchSongsResponse.create(),
//     );

//     return rawStream;
//   }
// }

// /// Specialized command for watching song details in real-time.
// class WatchSongDetailCommand extends SongWatchCommand<WatchSongDetailRequest,
//     WatchSongDetailResponse> {
//   const WatchSongDetailCommand(super.request);

//   @override
//   Stream<SocketResponse<WatchSongDetailResponse>> execute(
//     ServerStreamManager client,
//     WatchSongDetailRequest request,
//   ) {
//     return client.watchEvent(
//       event: getWebsocketEvent(request: request),
//       requestPayload: request,
//       responseInstance: WatchSongDetailResponse.create(),
//     );
//   }
// }

// // =============================================================================
// // SYNCHRONIZE COMMANDS
// // Maintain a two-way connection where both client and server exchange updates.
// // =============================================================================

// /// Base class to shorten the type signature for song watch commands.
// abstract class SongSyncCommand<Req, Res>
//     extends WebSocketSyncCommand<Req, Res, BidirectionalStreamManager> {
//   const SongSyncCommand(super.requestStream);
// }

// /// Specialized command for watching songs in real-time.
// class SyncSongsCommand extends SongSyncCommand<SyncSongsRequest, SyncSongsResponse> {
//   const SyncSongsCommand(super.requestStream);

//   @override
//   Stream<SocketResponse<SyncSongsResponse>> execute(
//           BidirectionalStreamManager client, Stream<SyncSongsRequest> actions) =>
//       client.streamSession(
//         event: getWebsocketEvent(request: SyncSongsRequest()),
//         actions: actions, 
//         responseInstance: SyncSongsResponse()
//       );
// }

// /// Specialized command for synchronizing song detail and playback state in real-time.
// class SyncSongDetailCommand extends SongSyncCommand<SyncSongDetailRequest,
//     SyncSongDetailResponse> {
//   const SyncSongDetailCommand(super.requestStream);

//   @override
//   Stream<SocketResponse<SyncSongDetailResponse>> execute(
//     BidirectionalStreamManager client,
//     Stream<SyncSongDetailRequest> actions,
//   ) =>
//       client.streamSession(
//         event: getWebsocketEvent(request: SyncSongDetailRequest()),
//         actions: actions,
//         responseInstance: SyncSongDetailResponse(),
//       );
// }