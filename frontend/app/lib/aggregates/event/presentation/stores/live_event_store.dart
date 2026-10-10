import 'dart:async';
import 'package:flutter/foundation.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/services/audio/audio_player.dart';
import 'package:app/services/audio/just_audio.dart';
import 'package:app/aggregates/event/domain/live_event_editor.dart';

typedef AudioOutput = Audio;

/// The live event screen store: the event, what it plays, its queue, votes and suggestions.
///
/// Fully stream-driven via [LiveEventEditor]. No polling timers.
/// Real-time collaborative updates stream through Chihuahua's reactive SyncStream.
class LiveEventStore {
  final LiveEventEditor editor;
  final AudioOutput Function() _newAudio;
  final DateTime Function() _now;

  final ValueNotifier<ItemState<EventSummary>> event = ValueNotifier(ItemState.initial());
  final ValueNotifier<ItemState<EventPlayback>> playback = ValueNotifier(ItemState.initial());
  final ValueNotifier<ListState<QueueEntry>> queue = ValueNotifier(ListState.initial());
  final ValueNotifier<bool> canControl = ValueNotifier(false);

  AudioOutput? _audio;
  Timer? _songEnd;
  bool _stopped = false;
  StreamSubscription<LiveEventContents>? _streamSub;
  StreamSubscription<bool>? _canControlSub;

  LiveEventStore(
    this.editor, {
    AudioOutput Function()? audio,
    DateTime Function() now = DateTime.now,
  })  : _newAudio = audio ?? (() => JustAudioOutput(now: now)),
        _now = now;

  Future<void> start() async {
    _streamSub = editor.stateStream.listen((contents) {
      _showPlayback(contents.playback);
      _showQueue(contents.queue);
    });
    _canControlSub = editor.canControlStream.listen((can) {
      _set(canControl, can);
    });

    _showPlayback(editor.currentPlayback);
    _showQueue(editor.currentQueue);
    _set(canControl, editor.canControl);

    await Future.wait([_loadEvent(), refresh()]);
  }

  void stop() {
    _stopped = true;
    _songEnd?.cancel();
    _streamSub?.cancel();
    _canControlSub?.cancel();
    _audio?.dispose();
    event.dispose();
    playback.dispose();
    queue.dispose();
    canControl.dispose();
  }

  Future<void> refresh() async {
    await Future.wait([_loadPlayback(), _loadQueue()]);
  }

  Future<void> togglePlay() async {
    final current = playback.value.data;
    if (current == null || current.track == null) {
      return next();
    }
    _showPlayback(await editor.setPlayback(
      editor.eventPublicId,
      editor.userPublicId,
      isPaused: !current.isPaused,
      position: current.isPaused ? current.position : current.positionAt(_now()),
    ));
  }

  Future<void> seek(Duration position) async {
    final current = playback.value.data;
    if (current == null) return;
    _showPlayback(await editor.setPlayback(
      editor.eventPublicId,
      editor.userPublicId,
      isPaused: current.isPaused,
      position: position,
    ));
  }

  Future<void> previous() async {
    await seek(Duration.zero);
  }

  Future<void> next() async {
    final res = await editor.playNext(editor.eventPublicId, editor.userPublicId);
    _showPlayback(res.playback);
    _showQueue(res.queue);
  }

  Future<void> vote(QueueEntry entry) async {
    final guessed = _guessedQueue(entry.publicId, votes: entry.voteCount + 1, hasVoted: true);
    _showQueue(guessed);
    try {
      final res = await editor.castVote(editor.eventPublicId, editor.userPublicId, entry.publicId);
      _showQueue(res.queue);
    } catch (_) {
      unawaited(refresh());
      rethrow;
    }
  }

  Future<void> suggest(EventTrack track) async {
    final res = await editor.suggestSong(editor.eventPublicId, editor.userPublicId, track.deezerId);
    _showQueue(res.queue);
    if (res.playback != null) {
      _showPlayback(res.playback!);
    }
  }

  Future<void> _loadEvent() async {
    _set(event, ItemState.loading(event.value.data));
    try {
      final loaded = await editor.event(editor.eventPublicId, editor.userPublicId);
      _set(event, ItemState.success(loaded));
    } on AppError catch (e) {
      _set(event, ItemState.error(e, event.value.data));
    }
  }

  Future<void> _loadPlayback() async {
    _set(playback, ItemState.loading(playback.value.data));
    try {
      final result = await editor.playback(editor.eventPublicId, editor.userPublicId);
      _showPlayback(result.playback);
      _set(canControl, result.canControl);
    } on AppError catch (e) {
      _set(playback, ItemState.error(e, playback.value.data));
    }
  }

  Future<void> _loadQueue() async {
    _set(queue, ListState.loading(queue.value.data));
    try {
      final loaded = await editor.queue(editor.eventPublicId, editor.userPublicId);
      _showQueue(loaded);
    } on AppError catch (e) {
      _set(queue, ListState.error(e, queue.value.data));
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
