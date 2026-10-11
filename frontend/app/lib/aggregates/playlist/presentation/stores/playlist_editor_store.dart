import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:fixnum/fixnum.dart';
import 'package:chihuahua/chihuahua.dart';

import 'package:drift/drift.dart';
import 'package:app/core/database/database.dart' hide Playlist, Event, User;
import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/models/playlist/playlist_details.dart';
import 'package:app/core/models/playlist/playlist_settings.dart';
import 'package:app/core/mapping/playlist.mapping.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/aggregates/playlist/domain/playlist.dart';
import 'package:app/gen/music_room/v1/dto/playlist.model.dart' as $m;
import 'package:app/gen/music_room/v1/services/playlist/playlist_repository.dart';
import 'package:app/gen/music_room/v1/services/playlist/playlist_state.dart';
import 'package:app/gen/music_room/v1/services/playlist_service.pb.dart';
import 'package:app/gen/chihuahua/v1/chihuahua.event.dart' as app_events;

typedef PlaylistContents = ({PlaylistDetails details, List<PlaylistEntry> songs});

/// The playlist page store: one playlist, its songs, and the edits to them.
///
/// Fully stream-driven via the generated [PlaylistEditor].
/// Optimistic CRDT updates flow reactively via [editor.stateStream].
class PlaylistEditorStore {
  static final Map<String, String> _coverCache = {};

  final PlaylistEditor editor;
  final LocalClockManager clockManager;
  final String userPublicId;
  final AppDatabase? db;

  final ValueNotifier<ItemState<PlaylistDetails>> details =
      ValueNotifier(ItemState.initial());
  final ValueNotifier<ListState<PlaylistEntry>> songs =
      ValueNotifier(ListState.initial());
  final ValueNotifier<bool> canEdit = ValueNotifier(false);

  PlaylistDetails? _cachedDetails;
  StreamSubscription<PlaylistState>? _stateSub;
  StreamSubscription<LocalCapabilities>? _capsSub;
  bool _stopped = false;

  PlaylistEditorStore({
    required this.editor,
    required this.clockManager,
    required this.userPublicId,
    this.db,
  });

  String get publicId => editor.aggregate.aggregateId;

  Future<void> start() async {
    if (db != null) {
      try {
        final cached = await (db!.select(db!.sessionMetadata)
              ..where((tbl) => tbl.key.like('cover:%')))
            .get();
        for (final row in cached) {
          final key = row.key.substring(6);
          _coverCache[key] = row.value;
        }
      } catch (_) {}
    }

    _stateSub = editor.stateStream.listen((state) {
      final contents = _stateToContents(state);
      _show(contents, force: true);
    });

    _capsSub = editor.capabilitiesStream.listen((caps) {
      _set(canEdit, caps.can('can_edit_songs'));
    });

    final currentContents = _stateToContents(editor.currentState);
    _show(currentContents);
    _set(canEdit, editor.can('can_edit_songs'));

    await refresh();
  }

  void stop() {
    _stopped = true;
    _stateSub?.cancel();
    _capsSub?.cancel();
    details.dispose();
    songs.dispose();
    canEdit.dispose();
  }

  void _cacheCover(String key, String url) {
    if (key.isEmpty || url.isEmpty) return;
    _coverCache[key] = url;
    if (db != null) {
      unawaited(db!.setSessionMetadata('cover:$key', url));
    }
  }

  Future<void> refresh() async {
    _set(details, ItemState.loading(details.value.data));
    _set(songs, ListState.loading(songs.value.data));
    try {
      final req = GetPlaylistRequest(
        playlistPublicId: publicId,
        viewerPublicId: userPublicId,
      );
      final (response, _) =
          await editor.client.commandContext.call<GetPlaylistRequest, GetPlaylistResponse>(
        event: app_events.EventRegistry.playlistService_getPlaylist,
        request: req,
      );

      _cachedDetails = response.playlist.toDetails();

      for (final s in response.songs) {
        if (s.hasSong() && s.song.coverUrl.isNotEmpty) {
          final cover = s.song.coverUrl;
          if (s.trackId.isNotEmpty) _cacheCover(s.trackId, cover);
          if (s.song.deezerSongId != Int64.ZERO) {
            _cacheCover(s.song.deezerSongId.toString(), cover);
          }
          _cacheCover(s.id.toString(), cover);
          if (s.song.title.isNotEmpty) _cacheCover(s.song.title, cover);
        }
      }

      final serverTracks = response.songs.map((s) {
        return $m.Track(
          trackId: s.trackId.isNotEmpty ? s.trackId : s.id.toString(),
          title: s.title.isNotEmpty ? s.title : (s.hasSong() ? s.song.title : ''),
          artist: s.artist.isNotEmpty
              ? s.artist
              : (s.hasSong() ? s.song.artistName : ''),
          durationMs: s.durationMs != Int64.ZERO
              ? s.durationMs
              : (s.hasSong() ? s.song.durationSeconds * 1000 : Int64.ZERO),
          positionMs: s.positionMs,
          isDeleted: s.isDeleted,
          isArchived: s.isArchived,
          lamportClock: s.lamportClock,
          clientId: s.clientId.isNotEmpty ? s.clientId : userPublicId,
          isOver: s.isOver,
          restoreSequence: s.restoreSequence,
          fractionalKey: s.fractionalKey,
          voteCount: Int64.ZERO,
        );
      }).toList();

      final fresh = Playlist.fromPersistence(
        snapshot: editor.currentState.copyWith(
          title: response.playlist.name,
          tracks: serverTracks,
        ),
        clockManager: clockManager,
      );
      editor.replaceAggregate(fresh);
      editor.notifyStateChanged();

      final contents = _stateToContents(editor.currentState);
      _show(contents, force: true);
      _set(canEdit, response.viewerCanEditSongs || editor.can('can_edit_songs'));
    } on AppError catch (error) {
      _set(details, ItemState.error(error, details.value.data));
      _set(songs, ListState.error(error, songs.value.data));
    } catch (_) {
      final contents = _stateToContents(editor.currentState);
      _show(contents, force: true);
      _set(canEdit, editor.can('can_edit_songs'));
    }
  }

  Future<void> add(EventTrack track, {bool allowDuplicate = false}) async {
    final trackIdStr = track.deezerId.toString();
    if (track.coverUrl != null && track.coverUrl!.isNotEmpty) {
      _cacheCover(trackIdStr, track.coverUrl!);
      if (track.title.isNotEmpty) _cacheCover(track.title, track.coverUrl!);
    }

    final activeTracks =
        editor.aggregate.tracks.where((t) => !t.isDeleted).toList();
    if (!allowDuplicate &&
        activeTracks.any((t) => t.trackId == trackIdStr)) {
      throw const ConflictError('Song already in playlist');
    }

    final validTracks =
        activeTracks.where((t) => t.fractionalKey.trim().isNotEmpty).toList();
    final prevKey =
        validTracks.isNotEmpty ? validTracks.last.fractionalKey : null;
    final fractionalKey = FractionalIndex.generate(
      prevKey: prevKey,
      nextKey: null,
      clientId: clockManager.clientId,
    );

    final trackPayload = $m.Track(
      trackId: trackIdStr,
      title: track.title,
      artist: track.artist,
      durationMs: Int64(track.duration.inMilliseconds),
      positionMs: Int64.ZERO,
      isDeleted: false,
      isArchived: false,
      lamportClock: clockManager.currentClock,
      clientId: clockManager.clientId,
      isOver: Int64.ZERO,
      restoreSequence: Int64.ZERO,
      fractionalKey: fractionalKey,
      voteCount: Int64.ZERO,
    );

    await editor.addSongToPlaylist(
      trackId: trackIdStr,
      trackPayload: trackPayload,
    );
  }

  Future<void> remove(PlaylistEntry entry) async {
    await editor.removeSongFromPlaylist(
      trackId: entry.id.toString(),
    );
  }

  Future<void> move(int from, int to) async {
    final shown = [...?songs.value.data];
    if (from == to ||
        from < 0 ||
        from >= shown.length ||
        to < 0 ||
        to >= shown.length) {
      return;
    }
    final entry = shown.removeAt(from);
    shown.insert(to, entry);
    _set(songs, _whole(shown));

    final activeTracks =
        editor.aggregate.tracks.where((t) => !t.isDeleted).toList();
    final fromIndex =
        activeTracks.indexWhere((t) => t.trackId == entry.id.toString());
    if (fromIndex == -1) return;

    final trackItem = activeTracks.removeAt(fromIndex);
    activeTracks.insert(to, trackItem);

    final rawPrevKey = to > 0 ? activeTracks[to - 1].fractionalKey : null;
    final rawNextKey =
        to < activeTracks.length - 1 ? activeTracks[to + 1].fractionalKey : null;

    final prevKey =
        (rawPrevKey != null && rawPrevKey.trim().isNotEmpty) ? rawPrevKey : null;
    final nextKey =
        (rawNextKey != null && rawNextKey.trim().isNotEmpty) ? rawNextKey : null;

    final newFractionalKey = FractionalIndex.generate(
      prevKey: prevKey,
      nextKey: nextKey,
      clientId: clockManager.clientId,
    );

    await editor.reorderPlaylistSong(
      trackId: entry.id.toString(),
      fractionalKey: newFractionalKey,
    );
  }

  Future<void> rename(String title) async {
    await editor.renamePlaylist(title: title);
  }

  Future<void> setVisibility(PlaylistVisibility visibility) async {
    await editor.setPlaylistVisibility(visibility: visibility.name);
  }

  Future<void> setEditLicense(EditLicense license) async {
    await editor.setPlaylistEditLicense(editLicense: license.name);
  }

  PlaylistContents _stateToContents(PlaylistState state) {
    final activeTracks = state.tracks.where((t) => !t.isDeleted).toList();
    final songs = activeTracks.map((t) {
      final id = int.tryParse(t.trackId) ?? t.trackId.hashCode;
      final cover = _coverCache[t.trackId] ??
          _coverCache[id.toString()] ??
          _coverCache[t.title];
      return PlaylistEntry(
        id: id,
        track: EventTrack(
          deezerId: id,
          title: t.title.isNotEmpty ? t.title : 'Track ${t.trackId}',
          artist: t.artist.isNotEmpty ? t.artist : 'Unknown Artist',
          duration: Duration(milliseconds: t.durationMs.toInt()),
          coverUrl: cover,
        ),
        fractionalKey: t.fractionalKey,
      );
    }).toList();

    final details = _cachedDetails?.copyWith(
          name: state.title.isNotEmpty ? state.title : _cachedDetails!.name,
          songCount: songs.length,
          revision: state.lamportClock.clock.toInt(),
        ) ??
        PlaylistDetails(
          publicId: state.aggregateId,
          name: state.title.isNotEmpty ? state.title : 'Playlist',
          visibility: PlaylistVisibility.public,
          editLicense: EditLicense.everyone,
          songCount: songs.length,
          totalDuration: Duration(
            milliseconds: activeTracks.fold<int>(
              0,
              (acc, t) => acc + t.durationMs.toInt(),
            ),
          ),
          revision: state.lamportClock.clock.toInt(),
        );

    return (details: details, songs: List<PlaylistEntry>.unmodifiable(songs));
  }

  bool _show(PlaylistContents contents, {bool force = false}) {
    final shown = details.value.data?.revision;
    if (!force && shown != null && contents.details.revision < shown) {
      _set(details, ItemState.success(details.value.data!));
      _set(songs, _whole(songs.value.data ?? const []));
      return false;
    }
    _set(details, ItemState.success(contents.details));
    _set(songs, _whole(contents.songs));
    return true;
  }

  static ListState<PlaylistEntry> _whole(List<PlaylistEntry> entries) =>
      ListState.success(entries, hasReachedEnd: true);

  void _set<T>(ValueNotifier<T> notifier, T value) {
    if (!_stopped) {
      notifier.value = value;
    }
  }
}
