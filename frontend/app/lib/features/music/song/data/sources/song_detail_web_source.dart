// import 'package:app/core/sources/http_source.dart';
// import 'package:app/core/sources/web_socket_source.dart';
// import 'package:app/core/models/song/song_event.dart';
// import 'package:app/gen/openapi_client/lib/api.dart';
// import 'package:app/core/models/song/song_detail.dart';
// import 'package:app/core/network/app_network.dart';

// // Conditionally imported alongside `song_grpc_source.dart`.
// //
// // Contains web-specific data sources executed exclusively when running on web browser
// // platforms (e.g., Chrome, Safari, Firefox).

// // =============================================================================
// // FETCH SOURCE
// // =============================================================================

// /// Web data source for executing single HTTP fetch requests for song data.
// class SongDetailFetchSource extends HttpSource<SongDetail, MusicServiceApi> {
//   @override
//   final MusicServiceApi client;

//   /// Creates a [SongDetailFetchSource] using the provided OpenAPI [client].
//   SongDetailFetchSource(super.client) : client = client;

//   /// Instantiates a [SongDetailFetchSource] bound to the HTTP client managed by [AppNetwork].
//   static SongDetailFetchSource create(AppNetwork appNetwork) =>
//       SongDetailFetchSource(MusicServiceApi(appNetwork.httpService.client));
// }

// // =============================================================================
// // WATCH SOURCE
// // =============================================================================

// /// Web data source for receiving server-sent real-time song updates via WebSocket.
// class SongDetailWatchSource extends StreamWebSocketSource<SongEvent> {
//   /// Creates a [SongDetailWatchSource] using the provided [streamClient].
//   SongDetailWatchSource(super.streamClient);

//   /// Instantiates a [SongDetailWatchSource] bound to the WebSocket client managed by [AppNetwork].
//   static SongDetailWatchSource create(AppNetwork appNetwork) =>
//       SongDetailWatchSource(appNetwork.websocketService.client);
// }

// // =============================================================================
// // Synchronize SOURCE
// // =============================================================================

// /// Web data source for bidirectional real-time song state synchronization via WebSocket.
// class SongDetailSyncSource extends DuplexWebSocketSource<SongEvent> {
//   /// Creates a [SongDetailSyncSource] using the provided [streamClient].
//   SongDetailSyncSource(super.streamClient);

//   /// Instantiates a [SongDetailSyncSource] bound to the WebSocket client managed by [AppNetwork].
//   static SongDetailWatchSource create(AppNetwork appNetwork) =>
//       SongDetailWatchSource(appNetwork.websocketService.client);
// }
