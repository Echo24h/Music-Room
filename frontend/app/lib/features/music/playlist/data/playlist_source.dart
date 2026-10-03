import 'package:app/core/mapping/playlist.mapping.dart';
import 'package:app/core/models/playlist/library_playlist.dart';
import 'package:app/core/models/playlist/playlist_settings.dart';
import 'package:app/core/models/playlist/playlist_summary.dart';
import 'package:app/core/network/app_network.dart';
import 'package:app/core/sources/grpc_source.dart';
import 'package:app/features/music/playlist/data/commands/playlist_grpc_commands.dart';
import 'package:app/gen/music_room/v1/services/playlist_service.pbgrpc.dart';

/// What the app needs from PlaylistService. An interface so stores can be
/// tested without a channel.
abstract interface class PlaylistApi {
  /// At most [limit] playlists for the Home "recent playlists" row: the ones
  /// played at the events of [userPublicId] (the signed-in user), most recent
  /// first, topped up with their own. The server decides the order.
  Future<List<PlaylistSummary>> recentPlaylists(String userPublicId, {int limit = 5});

  /// The Playlists tab's library, in one call: what [userPublicId] (the
  /// signed-in user) owns, what they were invited to, and their friends'
  /// public playlists. One call so switching pills needs no request; the
  /// server decides the order and each playlist's relation.
  Future<List<LibraryPlaylist>> library(String userPublicId);

  /// Public playlists whose name matches [query], newest first when it is
  /// empty. [pageToken] is the previous page's `nextPageToken`.
  Future<PlaylistResults> publicPlaylists(
      {String query = '', String? pageToken, int pageSize = 30});

  /// Creates an empty playlist owned by [ownerPublicId] (the signed-in user).
  Future<PlaylistSummary> createPlaylist(
    String ownerPublicId, {
    required String name,
    required PlaylistVisibility visibility,
    required EditLicense editLicense,
  });
}

/// Native gRPC implementation of [PlaylistApi]. Built with the network's
/// interceptors, so the session token is attached.
class PlaylistGrpcSource extends GrpcSource<void, PlaylistServiceClient> implements PlaylistApi {
  @override
  final PlaylistServiceClient client;

  PlaylistGrpcSource(super.channel, super.interceptors)
      : client = PlaylistServiceClient(channel, interceptors: interceptors);

  static PlaylistGrpcSource from(AppNetwork appNetwork) =>
      GrpcSource.create(appNetwork, PlaylistGrpcSource.new);

  /// Empty until the backend has ListRecentPlaylists (docs/todo.md §2): no
  /// RPC lists playlists yet, so the Home row shows its empty state.
  @override
  Future<List<PlaylistSummary>> recentPlaylists(String userPublicId, {int limit = 5}) async =>
      const [];

  /// Empty until the backend has ListLibraryPlaylists (docs/todo.md §2).
  @override
  Future<List<LibraryPlaylist>> library(String userPublicId) async => const [];

  /// Empty until the backend has SearchPublicPlaylists (docs/todo.md §2).
  @override
  Future<PlaylistResults> publicPlaylists({
    String query = '',
    String? pageToken,
    int pageSize = 30,
  }) async =>
      PlaylistResults.empty;

  @override
  Future<PlaylistSummary> createPlaylist(
    String ownerPublicId, {
    required String name,
    required PlaylistVisibility visibility,
    required EditLicense editLicense,
  }) async {
    final response = await CreatePlaylistCommand(CreatePlaylistRequest(
      ownerPublicId: ownerPublicId,
      name: name,
      visibility: visibility.wire,
      editLicense: editLicense.wire,
    ))(client);
    return response.playlist.toSummary();
  }
}
