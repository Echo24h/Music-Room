import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:fixnum/fixnum.dart';
import 'package:chihuahua/chihuahua.dart';

import 'package:app/core/errors/error_mapper.dart';
import 'package:app/core/mapping/event.mapping.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/services/audio/audio_player.dart';
import 'package:app/services/audio/just_audio.dart';
import 'package:app/gen/chihuahua/v1/chihuahua.event.dart' as app_events;
import 'package:app/gen/music_room/v1/dto/event.model.dart' as $event_model;
import 'package:app/gen/music_room/v1/dto/song.model.dart' as $song_model;
import 'package:app/gen/music_room/v1/services/event_service.pb.dart';
import 'package:app/gen/music_room/v1/services/event/event_repository.dart';
import 'package:app/gen/music_room/v1/services/event/event_state.dart';

typedef AudioOutput = Audio;

/// The live event screen store: the event, what it plays, its queue, votes and suggestions.
///
/// Fully stream-driven via the generated [EventEditor].
/// Real-time collaborative updates stream through Chihuahua's reactive SyncStream.
class LiveEventStore {
  final EventEditor editor;
  final String userPublicId;
  final AudioOutput Function() _newAudio;
  final DateTime Function() _now;

  final ValueNotifier<ItemState<EventSummary>> event = ValueNotifier(ItemState.initial());
  final ValueNotifier<ItemState<EventPlayback>> playback = ValueNotifier(ItemState.initial());
  final ValueNotifier<ListState<QueueEntry>> queue = ValueNotifier(ListState.initial());
  final ValueNotifier<bool> canControl = ValueNotifier(false);

  AudioOutput? _audio;
  Timer? _songEnd;
  bool _stopped = false;
  StreamSubscription<EventState>? _stateSub;
  StreamSubscription<LocalCapabilities>? _capsSub;

  LiveEventStore({
    required this.editor,
    required this.userPublicId,
    AudioOutput Function()? audio,
    DateTime Function() now = DateTime.now,
  })  : _newAudio = audio ?? (() => JustAudioOutput(now: now)),
        _now = now;

  String get eventPublicId => editor.aggregate.aggregateId;

  Future<void> start() async {
    _stateSub = editor.stateStream.listen((state) {
      _applyState(state);
    });

    _capsSub = editor.capabilitiesStream.listen((caps) {
      _set(canControl, caps.can('can_control_playback'));
    });

    _applyState(editor.currentState);
    _set(canControl, editor.can('can_control_playback'));

    await Future.wait([_loadEvent(), refresh()]);
  }

  void stop() {
    _stopped = true;
    _songEnd?.cancel();
    _stateSub?.cancel();
    _capsSub?.cancel();
    _audio?.dispose();
    event.dispose();
    playback.dispose();
    queue.dispose();
    canControl.dispose();
  }

  Future<void> refresh() async {
    await Future.wait([_loadPlayback(), _loadQueue()]);
  }

  void _applyState(EventState state) {
    // 1. Queue entries
    final activeEntries = state.queueEntries
        .where((e) => !e.isDeleted)
        .map((e) => e.toDomainQueueEntry())
        .toList();
    activeEntries.sort((a, b) {
      final voteCmp = b.voteCount.compareTo(a.voteCount);
      if (voteCmp != 0) return voteCmp;
      return a.publicId.compareTo(b.publicId);
    });
    _showQueue(activeEntries);

    // 2. Playback state
    if (state.currentTrackId.isNotEmpty || state.positionMs > 0 || !state.isPaused) {
      final matchingEntry = state.queueEntries
          .where((e) => e.queueEntryPublicId == state.currentTrackId || e.publicId == state.currentTrackId)
          .firstOrNull;
      final track = matchingEntry?.song?.toTrack() ?? playback.value.data?.track;
      final pb = EventPlayback(
        currentEntryId: int.tryParse(state.currentTrackId),
        track: track,
        isPaused: state.isPaused,
        position: Duration(milliseconds: state.positionMs),
        updatedAt: _now(),
      );
      _showPlayback(pb);
    }
  }

  Future<void> togglePlay() async {
    final current = playback.value.data;
    if (current == null || current.track == null) {
      return next();
    }
    final nextPaused = !current.isPaused;
    final position = nextPaused ? current.position : current.positionAt(_now());
    await editor.setEventPlayback(
      isPaused: nextPaused,
      positionMs: position.inMilliseconds,
    );
    _showPlayback(EventPlayback(
      currentEntryId: current.currentEntryId,
      track: current.track,
      isPaused: nextPaused,
      position: position,
      updatedAt: _now(),
    ));
  }

  Future<void> seek(Duration position) async {
    final current = playback.value.data;
    if (current == null) return;
    await editor.setEventPlayback(
      isPaused: current.isPaused,
      positionMs: position.inMilliseconds,
    );
    _showPlayback(EventPlayback(
      currentEntryId: current.currentEntryId,
      track: current.track,
      isPaused: current.isPaused,
      position: position,
      updatedAt: _now(),
    ));
  }

  Future<void> previous() async {
    await seek(Duration.zero);
  }

  Future<void> next() async {
    final q = queue.value.data ?? const <QueueEntry>[];
    if (q.isEmpty) return;
    final nextEntry = q.first;
    await editor.playNextInEventQueue(
      currentTrackId: nextEntry.publicId,
    );
  }

  Future<void> vote(QueueEntry entry) async {
    final guessed = _guessedQueue(entry.publicId, votes: entry.voteCount + 1, hasVoted: true);
    _showQueue(guessed);
    try {
      await editor.castVote(
        queueEntryPublicId: entry.publicId,
        voteCount: Int64(entry.voteCount + 1),
      );
    } catch (_) {
      unawaited(refresh());
      rethrow;
    }
  }

  Future<void> suggest(EventTrack track) async {
    final optId = 's_${track.deezerId}';
    final payload = $event_model.QueueEntry(
      id: Int64(track.deezerId),
      publicId: optId,
      eventId: Int64.ZERO,
      voteCount: Int64.ZERO,
      scoreReachedAt: Int64.ZERO,
      suggestedById: Int64.ZERO,
      viewerHasVoted: false,
      song: $song_model.SongDTO(
        id: Int64(track.deezerId),
        deezerSongId: Int64(track.deezerId),
        title: track.title,
        durationSeconds: Int64(track.duration.inSeconds),
        artistName: track.artist,
        deezerArtistId: Int64.ZERO,
        albumTitle: track.album,
        deezerAlbumId: Int64.ZERO,
        coverUrl: track.coverUrl ?? '',
        previewUrl: track.previewUrl ?? '',
      ),
      isDeleted: false,
      lamportClock: Int64.ZERO,
      clientId: userPublicId,
      queueEntryPublicId: optId,
      fractionalKey: '',
    );

    await editor.suggestSong(
      queueEntryPublicId: optId,
      queueEntryPayload: payload,
    );
  }

  Future<void> _loadEvent() async {
    _set(event, ItemState.loading(event.value.data));
    try {
      final (response, _) = await editor.client.commandContext.call<GetMusicEventRequest, GetMusicEventResponse>(
        event: app_events.EventRegistry.eventService_getMusicEvent,
        request: GetMusicEventRequest(
          publicId: eventPublicId,
          viewerPublicId: userPublicId,
        ),
      );
      _set(event, ItemState.success(response.event.toSummary()));
    } catch (e, st) {
      _set(event, ItemState.error(ErrorMapper.from(e, st), event.value.data));
    }
  }

  Future<void> _loadPlayback() async {
    _set(playback, ItemState.loading(playback.value.data));
    try {
      final (response, _) = await editor.client.commandContext.call<GetEventPlaybackRequest, GetEventPlaybackResponse>(
        event: app_events.EventRegistry.eventService_getEventPlayback,
        request: GetEventPlaybackRequest(
          eventPublicId: eventPublicId,
          viewerPublicId: userPublicId,
        ),
      );
      _showPlayback(response.playback.toPlayback());
      _set(canControl, response.viewerCanControl || editor.can('can_control_playback'));
    } catch (e, st) {
      _set(playback, ItemState.error(ErrorMapper.from(e, st), playback.value.data));
    }
  }

  Future<void> _loadQueue() async {
    _set(queue, ListState.loading(queue.value.data));
    try {
      final (response, _) = await editor.client.commandContext.call<ListEventQueueRequest, ListEventQueueResponse>(
        event: app_events.EventRegistry.eventService_listEventQueue,
        request: ListEventQueueRequest(
          eventPublicId: eventPublicId,
          viewerPublicId: userPublicId,
        ),
      );
      final loaded = [for (final e in response.queue) e.toQueueEntry()];
      _showQueue(loaded);
    } catch (e, st) {
      _set(queue, ListState.error(ErrorMapper.from(e, st), queue.value.data));
    }
  }

  void _showPlayback(EventPlayback next) {
    _set(playback, ItemState.success(next));
    _scheduleSongEnd(next);
    _syncAudio(next);
  }

  void _showQueue(List<QueueEntry> next) {
    _set(queue, ListState.success(next, hasReachedEnd: true));
  }

  List<QueueEntry> _guessedQueue(String entryPublicId, {required int votes, required bool hasVoted}) {
    return [
      for (final e in queue.value.data ?? const <QueueEntry>[])
        if (e.publicId == entryPublicId)
          e.copyWith(voteCount: votes, viewerHasVoted: hasVoted)
        else
          e,
    ];
  }

  void _scheduleSongEnd(EventPlayback current) {
    _songEnd?.cancel();
    final track = current.track;
    if (_stopped || current.isPaused || track == null) return;
    final remaining = track.duration - current.positionAt(_now());
    if (remaining > Duration.zero) {
      _songEnd = Timer(remaining, () {
        if (!_stopped) refresh();
      });
    }
  }

  void _syncAudio(EventPlayback current) {
    if (_stopped || !canControl.value) {
      _audio?.dispose();
      _audio = null;
      return;
    }
    _audio ??= _newAudio();
    _audio!.follow(current);
  }

  void _set<T>(ValueNotifier<T> notifier, T value) {
    if (!_stopped) {
      notifier.value = value;
    }
  }
}
