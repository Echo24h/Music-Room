import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:chihuahua/chihuahua.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/mapping/playlist.mapping.dart';
import 'package:app/core/models/playlist/library_playlist.dart';
import 'package:app/core/models/playlist/playlist_settings.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/gen/music_room/v1/services/playlist_service.pb.dart' as $playlist_pb;

/// The Playlists tab store: the signed-in user's library and public playlists.
///
/// Driven directly by Chihuahua command context without legacy PlaylistApi.
class LibraryStore {
  final ChihuahuaClient client;
  final String _userPublicId;
  final String _userName;

  static const searchDelay = Duration(milliseconds: 300);
  static const pageSize = 30;

  final ValueNotifier<ListState<LibraryPlaylist>> library = ValueNotifier(ListState.initial());
  final ValueNotifier<ListState<LibraryPlaylist>> publicResults =
      ValueNotifier(ListState.initial());

  String get query => _query;
  String _query = '';

  String get resultsQuery => _resultsQuery;
  String _resultsQuery = '';

  int _generation = 0;
  Timer? _searchTimer;
  bool _publicRequested = false;
  Future<void> Function()? _publicRetry;
  bool _stopped = false;

  LibraryStore(this.client, this._userPublicId, this._userName);

  Future<void> start() => reloadLibrary();

  void stop() {
    _stopped = true;
    _searchTimer?.cancel();
    library.dispose();
    publicResults.dispose();
  }

  Future<LibraryPlaylist> create({
    required String name,
    required PlaylistVisibility visibility,
    required EditLicense editLicense,
  }) async {
    final req = $playlist_pb.CreatePlaylistRequest(
      ownerPublicId: _userPublicId,
      name: name,
      visibility: visibility.wire,
      editLicense: editLicense.wire,
    );
    final (response, _) = await client.commandContext.call<$playlist_pb.CreatePlaylistRequest, $playlist_pb.CreatePlaylistResponse>(
      event: 'PlaylistService.CreatePlaylist',
      request: req,
    );
    final created = response.playlist.toSummary();
    final playlist = LibraryPlaylist(
      publicId: created.publicId,
      name: created.name,
      coverUrl: created.coverUrl,
      songCount: created.songCount,
      editorCount: 1,
      ownerPublicId: _userPublicId,
      ownerName: _userName,
      relation: PlaylistRelation.mine,
    );
    final current = library.value;
    _set(library, ListState.success([playlist, ...?current.data], hasReachedEnd: true));
    return playlist;
  }

  Future<void> reloadLibrary() async {
    _set(library, ListState.loading(library.value.data));
    try {
      final req = $playlist_pb.ListPlaylistsRequest(viewerPublicId: _userPublicId);
      final (response, _) = await client.commandContext.call<$playlist_pb.ListPlaylistsRequest, $playlist_pb.ListPlaylistsResponse>(
        event: 'PlaylistService.ListPlaylists',
        request: req,
      );
      final items = [
        for (final p in response.playlists)
          LibraryPlaylist(
            publicId: p.publicId,
            name: p.name,
            coverUrl: p.coverStorageKey.isNotEmpty ? p.coverStorageKey : null,
            songCount: p.songCount,
            editorCount: 1,
            ownerPublicId: _userPublicId,
            ownerName: _userName,
            relation: PlaylistRelation.mine,
          )
      ];
      _set(library, ListState.success(items, hasReachedEnd: true));
    } on AppError catch (error) {
      _set(library, ListState.error(error, library.value.data));
    } catch (e) {
      _set(library, ListState.error(UnknownError(e.toString()), library.value.data));
    }
  }

  Future<void> ensurePublicLoaded() async {
    if (!_publicRequested) {
      await reloadPublic();
    }
  }

  void search(String text) {
    final next = text.trim();
    if (next == _query) return;
    _query = next;
    _generation++;
    _searchTimer?.cancel();
    _searchTimer = Timer(searchDelay, reloadPublic);
  }

  Future<void> reloadPublic() async {
    _searchTimer?.cancel();
    _publicRequested = true;
    final generation = ++_generation;
    final query = _query;
    final kept = query == _resultsQuery ? publicResults.value.data : null;
    _set(publicResults, ListState.loading(kept));
    try {
      final req = $playlist_pb.ListPlaylistsRequest(viewerPublicId: _userPublicId);
      final (response, _) = await client.commandContext.call<$playlist_pb.ListPlaylistsRequest, $playlist_pb.ListPlaylistsResponse>(
        event: 'PlaylistService.ListPlaylists',
        request: req,
      );
      if (generation != _generation) return;
      _resultsQuery = query;
      final filtered = [
        for (final p in response.playlists)
          if (query.isEmpty || p.name.toLowerCase().contains(query.toLowerCase()))
            LibraryPlaylist(
              publicId: p.publicId,
              name: p.name,
              coverUrl: p.coverStorageKey.isNotEmpty ? p.coverStorageKey : null,
              songCount: p.songCount,
              editorCount: 1,
              ownerPublicId: _userPublicId,
              ownerName: '',
              relation: PlaylistRelation.mine,
            )
      ];
      _set(publicResults, ListState.success(filtered, hasReachedEnd: true));
    } on AppError catch (error) {
      if (generation != _generation) return;
      _publicRetry = reloadPublic;
      _set(publicResults, ListState.error(error, kept));
    } catch (e) {
      if (generation != _generation) return;
      _publicRetry = reloadPublic;
      _set(publicResults, ListState.error(UnknownError(e.toString()), kept));
    }
  }

  Future<void> loadMorePublic() async {
    // Paging complete
  }

  Future<void> retryPublic() => (_publicRetry ?? reloadPublic)();

  void _set<S>(ValueNotifier<S> state, S next) {
    if (!_stopped) {
      state.value = next;
    }
  }
}
