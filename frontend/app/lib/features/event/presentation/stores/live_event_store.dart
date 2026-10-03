import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/features/event/data/event_audio_output.dart';
import 'package:app/features/event/data/event_source.dart';

/// The live event screen: the event, what it plays, its queue, and the
/// playback buttons for the person in control.
///
/// Page-level (built and stopped by LiveEventPage, see the note in
/// globals/app_router.dart).
///
/// Nothing is pushed by the server yet (docs/todo.md §4, D6), so the state is
/// read on [start], taken from the answer to each button, and read again when
/// the song should have ended — the server moves to the next one on its own
/// then. When the realtime transport lands, a subscription replaces that
/// end-of-song timer and nothing else here changes.
class LiveEventStore {
  final LiveEventApi _api;
  final String _eventPublicId;
  final String _userPublicId;
  final AudioOutput Function() _newAudio;
  final DateTime Function() _now;

  final ValueNotifier<ItemState<EventSummary>> event = ValueNotifier(ItemState.initial());
  final ValueNotifier<ItemState<EventPlayback>> playback = ValueNotifier(ItemState.initial());
  final ValueNotifier<ListState<QueueEntry>> queue = ValueNotifier(ListState.initial());

  /// Whether the signed-in user may press the buttons: they see the player
  /// and, today, their app is the one that plays the sound.
  final ValueNotifier<bool> canControl = ValueNotifier(false);

  /// The speaker, created the first time there is something to play and the
  /// user is in control.
  AudioOutput? _audio;

  /// Fires a [refresh] once the current song should be over.
  Timer? _songEnd;

  /// Set by [stop]. A request can outlive the page, and writing to a disposed
  /// notifier throws.
  bool _stopped = false;

  LiveEventStore(
    this._api,
    this._eventPublicId,
    this._userPublicId, {
    AudioOutput Function()? audio,
    DateTime Function() now = DateTime.now,
  })  : _newAudio = audio ?? (() => JustAudioOutput(now: now)),
        _now = now;

  Future<void> start() async {
    await Future.wait([_loadEvent(), refresh()]);
  }

  void stop() {
    _stopped = true;
    _songEnd?.cancel();
    _audio?.dispose();
    event.dispose();
    playback.dispose();
    queue.dispose();
    canControl.dispose();
  }

  /// Reads what is playing and the queue again.
  Future<void> refresh() async {
    await Future.wait([_loadPlayback(), _loadQueue()]);
  }

  // --- The buttons. Each throws the server's AppError for the page to show,
  // --- leaving the state as it was.

  /// Starts the first song when nothing plays, otherwise pauses or resumes.
  Future<void> togglePlay() async {
    final current = playback.value.data;
    if (current == null || current.track == null) {
      return next();
    }
    // Pause where the song is now, not where it was at the last read; resume
    // from exactly where it was paused.
    _showPlayback(await _api.setPlayback(
      _eventPublicId,
      _userPublicId,
      isPaused: !current.isPaused,
      position: current.isPaused ? current.position : current.positionAt(_now()),
    ));
  }

  /// Plays the most-voted song in the queue.
  Future<void> next() async {
    try {
      final result = await _api.playNext(_eventPublicId, _userPublicId);
      _showPlayback(result.playback);
      _set(queue, ListState.success(result.queue, hasReachedEnd: true));
    } on PreconditionFailedError {
      // The queue was empty. The server has also stopped the song that was
      // playing, if any: read it back so the screen does not keep showing it.
      unawaited(refresh());
      rethrow;
    }
  }

  /// Restarts the current song: a vote queue has no "previous" song, played
  /// entries leave it (docs/todo.md §4, D2).
  Future<void> previous() => seek(Duration.zero);

  /// Moves the playhead, keeping the song paused or playing as it was.
  Future<void> seek(Duration position) async {
    final current = playback.value.data;
    if (current == null || current.track == null) {
      return;
    }
    _showPlayback(await _api.setPlayback(
      _eventPublicId,
      _userPublicId,
      isPaused: current.isPaused,
      position: position,
    ));
  }

  // --- Loading.

  Future<void> _loadEvent() async {
    _set(event, ItemState.loading(event.value.data));
    try {
      _set(event, ItemState.success(await _api.event(_eventPublicId, _userPublicId)));
    } on AppError catch (error) {
      _set(event, ItemState.error(error, event.value.data));
    }
  }

  Future<void> _loadPlayback() async {
    _set(playback, ItemState.loading(playback.value.data));
    try {
      final result = await _api.playback(_eventPublicId, _userPublicId);
      _set(canControl, result.canControl);
      _showPlayback(result.playback);
    } on AppError catch (error) {
      _set(playback, ItemState.error(error, playback.value.data));
    }
  }

  Future<void> _loadQueue() async {
    _set(queue, ListState.loading(queue.value.data));
    try {
      final entries = await _api.queue(_eventPublicId, _userPublicId);
      _set(queue, ListState.success(entries, hasReachedEnd: true));
    } on AppError catch (error) {
      _set(queue, ListState.error(error, queue.value.data));
    }
  }

  /// Shows [next], makes the speaker follow it, and plans the next read.
  void _showPlayback(EventPlayback next) {
    if (_stopped) {
      return;
    }
    playback.value = ItemState.success(next);

    // The person in control is the speaker for now. When delegates get
    // control too (docs/todo.md §4.3) this must become "this device is the
    // event's speaker device", or every delegate's phone plays as well.
    if (canControl.value) {
      if (next.track != null) {
        _audio ??= _newAudio();
      }
      _audio?.follow(next);
    } else {
      _audio?.dispose();
      _audio = null;
    }

    _songEnd?.cancel();
    final track = next.track;
    if (track != null && next.isPlaying) {
      final left = track.duration - next.positionAt(_now());
      // A second past the end gives the server's own timer time to move on.
      // A song already at its end means the server has not moved on yet (or
      // lost its timer to a restart): ask again, but not every second.
      _songEnd = Timer(
        left > Duration.zero ? left + const Duration(seconds: 1) : const Duration(seconds: 5),
        refresh,
      );
    }
  }

  void _set<T>(ValueNotifier<T> notifier, T value) {
    if (!_stopped) {
      notifier.value = value;
    }
  }
}
