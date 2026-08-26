// import 'package:app/core/sources/http_source.dart';
// import 'package:app/core/sources/web_socket_source.dart';
// import 'package:app/core/models/song/song_event.dart';
// import 'package:app/gen/openapi_client/lib/api.dart';
// import 'package:app/core/models/song/song.dart';
// import 'package:app/core/network/app_network.dart';

// // Conditionally imported alongside `song_grpc_source.dart`.
// //
// // Contains web-specific data sources executed exclusively when running on web browser
// // platforms (e.g., Chrome, Safari, Firefox).

// // =============================================================================
// // FETCH SOURCE
// // =============================================================================

// /// Web data source for executing single HTTP fetch requests for song data.
// class SongFetchSource extends HttpSource<Song, MusicServiceApi> {
//   @override
//   final MusicServiceApi client;

//   /// Creates a [SongFetchSource] using the provided OpenAPI [client].
//   SongFetchSource(super.client) : client = client;

//   /// Instantiates a [SongFetchSource] bound to the HTTP client managed by [AppNetwork].
//   static SongFetchSource create(AppNetwork appNetwork) =>
//       SongFetchSource(MusicServiceApi(appNetwork.httpService.client));
// }

// // =============================================================================
// // WATCH SOURCE
// // =============================================================================

// /// Web data source for receiving server-sent real-time song updates via WebSocket.
// class SongWatchSource extends StreamWebSocketSource<SongEvent> {
//   /// Creates a [SongWatchSource] using the provided [streamClient].
//   SongWatchSource(super.streamClient);

//   /// Instantiates a [SongWatchSource] bound to the WebSocket client managed by [AppNetwork].
//   static SongWatchSource create(AppNetwork appNetwork) =>
//       SongWatchSource(appNetwork.websocketService.client);
// }

// // =============================================================================
// // Synchronize SOURCE
// // =============================================================================

// /// Web data source for bidirectional real-time song state synchronization via WebSocket.
// class SongSyncSource extends DuplexWebSocketSource<SongEvent> {
//   /// Creates a [SongSyncSource] using the provided [streamClient].
//   SongSyncSource(super.streamClient);

//   /// Instantiates a [SongSyncSource] bound to the WebSocket client managed by [AppNetwork].
//   static SongWatchSource create(AppNetwork appNetwork) =>
//       SongWatchSource(appNetwork.websocketService.client);
// }
