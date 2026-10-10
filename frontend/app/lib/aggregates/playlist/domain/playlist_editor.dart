import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:fixnum/fixnum.dart';
import 'package:chihuahua/chihuahua.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/models/playlist/playlist_details.dart';
import 'package:app/core/models/playlist/playlist_settings.dart';
import 'package:app/core/mapping/playlist.mapping.dart';
import 'package:app/aggregates/playlist/domain/playlist.dart';
import 'package:app/gen/music_room/v1/dto/playlist.mapper.dart';
import 'package:app/gen/music_room/v1/dto/playlist.model.dart' as $m;
import 'package:app/gen/music_room/v1/services/playlist/playlist.dart';
import 'package:app/gen/music_room/v1/services/playlist/playlist_persistence.dart';
import 'package:app/gen/music_room/v1/services/playlist/playlist_repository.dart';
import 'package:app/gen/music_room/v1/services/playlist/playlist_state.dart';
import 'package:app/gen/music_room/v1/services/playlist_service.pb.dart';

/// Domain reactive editor for a single playlist aggregate.
///
/// Extends the generated [PlaylistBaseEditor] to inherit optimistic mutations,
/// CRDT conflict resolution, Lamport clock barriers, and outbox dispatching.
class PlaylistEditor extends PlaylistBaseEditor<PlaylistPersistence> {
  final String publicId;
  final String userPublicId;
  final LocalClockManager clockManager;

  PlaylistDetails? _cachedDetails;
  ChihuahuaSyncStream<PlaylistStreamEvent, PlaylistStreamEvent>? _syncStream;

  PlaylistEditor({
    required PlaylistBase aggregate,
    required ChihuahuaClient client,
    required PlaylistPersistence db,
    required this.publicId,
    required this.userPublicId,
    required this.clockManager,
  }) : super(aggregate, client, db);

  factory PlaylistEditor.create({
    required ChihuahuaClient client,
    required PlaylistPersistence db,
    required String publicId,
    required String userPublicId,
    LocalClockManager? clockManager,
  }) {
    final effectiveClock = clockManager ??
        LocalClockManager(
          clientId: userPublicId,
          initialClock: Int64.ZERO,
        );
    final playlist = Playlist(
      aggregateId: publicId,
      clockManager: effectiveClock,
    );
    return PlaylistEditor(
      aggregate: playlist,
      client: client,
      db: db,
      publicId: publicId,
      userPublicId: userPublicId,
      clockManager: effectiveClock,
    );
  }

  // ---------------------------------------------------------------------------
  // Reactive Streams & UI State
  // ---------------------------------------------------------------------------

  Stream<PlaylistContents> get contentsStream => stateStream.map(_stateToContents);

  Stream<bool> get canEditStream =>
      capabilitiesStream.map((caps) => caps.can('can_edit_songs'));

  bool get canEdit => can('can_edit_songs');

  PlaylistContents? get currentContents => _stateToContents(currentState);

  PlaylistContents _stateToContents(PlaylistState state) {
    final activeTracks = state.tracks.where((t) => !t.isDeleted).toList();
    final songs = activeTracks.map((t) {
      final id = int.tryParse(t.trackId) ?? t.trackId.hashCode;
      return PlaylistEntry(
        id: id,
        track: EventTrack(
          deezerId: id,
          title: t.title.isNotEmpty ? t.title : 'Track ${t.trackId}',
          artist: t.artist.isNotEmpty ? t.artist : 'Unknown Artist',
          duration: Duration(milliseconds: t.durationMs.toInt()),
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

  // ---------------------------------------------------------------------------
  // PlaylistEditorApi Implementation
  // ---------------------------------------------------------------------------

  Future<({PlaylistDetails details, List<PlaylistEntry> songs, bool canEdit})>
      openPlaylist(
    String publicId,
    String viewerPublicId,
  ) async {
    try {
      final req = GetPlaylistRequest(
        playlistPublicId: publicId,
        viewerPublicId: viewerPublicId,
      );
      final (response, _) =
          await client.commandContext.call<GetPlaylistRequest, GetPlaylistResponse>(
        event: 'PlaylistService.GetPlaylist',
        request: req,
      );

      _cachedDetails = response.playlist.toDetails();

      // Hydrate aggregate with server songs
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
          clientId: s.clientId.isNotEmpty ? s.clientId : viewerPublicId,
          isOver: s.isOver,
          restoreSequence: s.restoreSequence,
          fractionalKey: s.fractionalKey,
        );
      }).toList();

      final fresh = Playlist.fromPersistence(
        snapshot: currentState.copyWith(
          title: response.playlist.name,
          tracks: serverTracks,
        ),
        clockManager: clockManager,
      );
      replaceAggregate(fresh);
      notifyStateChanged();

      _attachSyncStream();

      final contents = _stateToContents(currentState);
      return (
        details: contents.details,
        songs: contents.songs,
        canEdit: response.viewerCanEditSongs || can('can_edit_songs'),
      );
    } catch (e) {
      if (e is AppError) rethrow;
      _attachSyncStream();
      final contents = _stateToContents(currentState);
      return (
        details: contents.details,
        songs: contents.songs,
        canEdit: can('can_edit_songs'),
      );
    }
  }

  void _attachSyncStream() {
    if (_syncStream != null) return;
    const streamKey = 'music_room.v1.PlaylistService/SynchronizePlaylist';

    try {
      _syncStream = client.commandContext
          .synchronize<PlaylistStreamEvent, PlaylistStreamEvent>(
        event: 'PlaylistService.SynchronizePlaylist',
        streamId: aggregate.aggregateId,
        headers: {
          'x-playlist-id': aggregate.aggregateId,
        },
      );

      registerStreamChannel(
        streamKey: streamKey,
        channel: _syncStream!,
      );

      _syncStream!.stream.listen(_handleServerStreamEvent);
    } catch (e) {
      debugPrint('Could not attach playlist sync stream: $e');
    }
  }

  void _handleServerStreamEvent(PlaylistStreamEvent event) {
    bool changed = false;
    switch (event.whichPayload()) {
      case PlaylistStreamEvent_Payload.addSong:
        aggregate.addSongToPlaylist(
          trackPayload: event.addSong.trackPayload.toDomain(),
          clock: (
            clock: event.addSong.lamportClock,
            clientId: clockManager.clientId,
          ),
        );
        changed = true;
        break;
      case PlaylistStreamEvent_Payload.removeSong:
        aggregate.removeSongFromPlaylist(
          trackId: event.removeSong.trackId,
          clock: (
            clock: event.removeSong.lamportClock,
            clientId: clockManager.clientId,
          ),
        );
        changed = true;
        break;
      case PlaylistStreamEvent_Payload.reorderSong:
        aggregate.reorderPlaylistSong(
          trackId: event.reorderSong.trackId,
          fractionalKey: event.reorderSong.fractionalKey,
        );
        changed = true;
        break;
      case PlaylistStreamEvent_Payload.renamePlaylist:
        aggregate.renamePlaylist(
          title: event.renamePlaylist.title,
          clock: (
            clock: event.renamePlaylist.lamportClock,
            clientId: clockManager.clientId,
          ),
        );
        changed = true;
        break;
      case PlaylistStreamEvent_Payload.setVisibility:
        aggregate.setPlaylistVisibility(
          visibility: event.setVisibility.visibility,
          clock: (
            clock: event.setVisibility.lamportClock,
            clientId: clockManager.clientId,
          ),
        );
        changed = true;
        break;
      case PlaylistStreamEvent_Payload.setLicense:
        aggregate.setPlaylistEditLicense(
          editLicense: event.setLicense.editLicense,
          clock: (
            clock: event.setLicense.lamportClock,
            clientId: clockManager.clientId,
          ),
        );
        changed = true;
        break;
      case PlaylistStreamEvent_Payload.notSet:
        break;
    }
    if (changed) {
      notifyStateChanged();
    }
  }

  Future<PlaylistContents> addSong(
    String publicId,
    String userPublicId,
    int deezerId, {
    bool allowDuplicate = false,
  }) async {
    final activeTracks = aggregate.tracks.where((t) => !t.isDeleted).toList();
    if (!allowDuplicate &&
        activeTracks.any((t) => t.trackId == deezerId.toString())) {
      throw const ConflictError('Song already in playlist');
    }

    final prevKey = activeTracks.isNotEmpty ? activeTracks.last.fractionalKey : null;
    final fractionalKey = FractionalIndex.generate(
      prevKey: prevKey,
      nextKey: null,
      clientId: clockManager.clientId,
    );

    final trackPayload = $m.Track(
      trackId: deezerId.toString(),
      title: 'Song $deezerId',
      artist: 'Unknown Artist',
      durationMs: Int64(180000),
      positionMs: Int64.ZERO,
      isDeleted: false,
      isArchived: false,
      lamportClock: clockManager.currentClock,
      clientId: clockManager.clientId,
      isOver: Int64.ZERO,
      restoreSequence: Int64.ZERO,
      fractionalKey: fractionalKey,
    );

    await addSongToPlaylist(
      trackId: deezerId.toString(),
      trackPayload: trackPayload,
    );

    return _stateToContents(currentState);
  }

  Future<PlaylistContents> removeSong(
    String publicId,
    String userPublicId,
    int entryId,
  ) async {
    await removeSongFromPlaylist(trackId: entryId.toString());
    return _stateToContents(currentState);
  }

  Future<PlaylistContents> moveSong(
    String publicId,
    String userPublicId,
    int entryId, {
    required int afterEntryId,
  }) async {
    final activeTracks = aggregate.tracks.where((t) => !t.isDeleted).toList();
    final fromIndex =
        activeTracks.indexWhere((t) => t.trackId == entryId.toString());
    if (fromIndex == -1) {
      throw const NotFoundError('Row to move not found');
    }

    final entry = activeTracks.removeAt(fromIndex);
    int insertIndex = 0;
    if (afterEntryId != 0) {
      final afterIdx =
          activeTracks.indexWhere((t) => t.trackId == afterEntryId.toString());
      if (afterIdx == -1) {
        throw const NotFoundError('Anchor row not found');
      }
      insertIndex = afterIdx + 1;
    }
    activeTracks.insert(insertIndex, entry);

    final prevKey =
        insertIndex > 0 ? activeTracks[insertIndex - 1].fractionalKey : null;
    final nextKey = insertIndex < activeTracks.length - 1
        ? activeTracks[insertIndex + 1].fractionalKey
        : null;

    final newFractionalKey = FractionalIndex.generate(
      prevKey: prevKey,
      nextKey: nextKey,
      clientId: clockManager.clientId,
    );

    await reorderPlaylistSong(
      trackId: entryId.toString(),
      fractionalKey: newFractionalKey,
    );

    return _stateToContents(currentState);
  }

  @override
  void dispose() {
    _syncStream?.sink.close();
    super.dispose();
  }
}
