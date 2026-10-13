import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/features/event/data/event_audio_output.dart';
import 'package:app/features/event/data/event_source.dart';

/// The live event screen: the event, what it plays, its queue, the votes and
/// suggestions, and the playback buttons for the person in control.
///
/// Page-level (built and stopped by LiveEventPage, see the note in
/// globals/app_router.dart).
///
/// Nothing is pushed by the server yet (docs/todo.md §4, D6), so the state is
/// read on [start], taken from the answer to each button, read again when the
/// song should have ended — the server moves to the next one on its own then
/// — and read every [pollEvery] while the screen is open, so the other
/// guests' votes and the host's pause show up. When the realtime transport
/// lands, a subscription replaces both timers and nothing else here changes
/// (docs/todo.md §5).
class LiveEventStore {
  final LiveEventApi _api;
  final String _eventPublicId;
  final String _userPublicId;
  final AudioOutput Function() _newAudio;
  final DateTime Function() _now;

  /// How often the playback and the queue are read again while the screen is
  /// open. A stand-in for the realtime subscription: 5 s keeps the vote counts
  /// close enough to live for one cheap indexed read per guest.
  final Duration pollEvery;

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

  /// Fires a [refresh] every [pollEvery].
  Timer? _poll;

  /// A poll is still waiting for its answers: the next tick is skipped rather
  /// than stacking reads on a slow connection.
  bool _polling = false;

  /// Votes and suggestions sent and not answered yet. A tick is skipped
  /// meanwhile: their own answer carries the queue.
  int _writesInFlight = 0;

  /// Bumped by every write to [queue]. A read answers with the queue as it
  /// was when it started, so one that started before a vote's or a
  /// suggestion's answer arrived is dropped: it would hide what was just
  /// sent.
  int _queueGeneration = 0;

  /// Set by [stop]. A request can outlive the page, and writing to a disposed
  /// notifier throws.
  bool _stopped = false;

  LiveEventStore(
    this._api,
    this._eventPublicId,
    this._userPublicId, {
    AudioOutput Function()? audio,
    DateTime Function() now = DateTime.now,
    this.pollEvery = const Duration(seconds: 5),
  })  : _newAudio = audio ?? (() => platformAudioOutput(now: now)),
        _now = now;

  Future<void> start() async {
    _poll = Timer.periodic(pollEvery, (_) => _pollOnce());
    await Future.wait([_loadEvent(), refresh()]);
  }

  void stop() {
    _stopped = true;
    _songEnd?.cancel();
    _poll?.cancel();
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
      _showQueue(result.queue);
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

  /// Upvotes [entry] and shows the queue the server answers with, re-sorted.
  /// Throws the server's [AppError], or [NotFoundError] when the song has
  /// left the queue (it started playing meanwhile).
  Future<void> vote(QueueEntry entry) async {
    _writesInFlight++;
    try {
      final ({bool accepted, List<QueueEntry> queue}) result;
      try {
        result = await _api.castVote(_eventPublicId, _userPublicId, entry.publicId);
      } on NotFoundError {
        // The interceptor no longer finds the entry: read the queue so it
        // leaves the screen too.
        unawaited(_loadQueue());
        rethrow;
      }
      _showQueue(result.queue);
      // Not counted and gone from the queue: it was played. Not counted and
      // still there: already voted, which the queue now shows.
      if (!result.accepted && !result.queue.any((e) => e.publicId == entry.publicId)) {
        throw const NotFoundError('the song left the queue');
      }
    } finally {
      _writesInFlight--;
    }
  }

  /// Adds [track] (a search result) to the queue and shows the queue the
  /// server answers with; it comes with no votes, so at the bottom of it. If
  /// nothing was playing, the server starts it at once, and the screen shows
  /// that too. Throws the server's [AppError]: [ConflictError] when the song
  /// is already queued or playing.
  Future<void> suggest(EventTrack track) async {
    _writesInFlight++;
    try {
      final result = await _api.suggestSong(_eventPublicId, _userPublicId, track.deezerId);
      _showQueue(result.queue);
      final started = result.playback;
      if (started != null) {
        _showPlayback(started);
      }
    } finally {
      _writesInFlight--;
    }
  }

  // --- Loading.

  Future<void> _pollOnce() async {
    if (_stopped || _polling || _writesInFlight > 0) {
      return;
    }
    _polling = true;
    try {
      await refresh();
    } finally {
      _polling = false;
    }
  }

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
    final generation = ++_queueGeneration;
    _set(queue, ListState.loading(queue.value.data));
    try {
      final entries = await _api.queue(_eventPublicId, _userPublicId);
      if (generation == _queueGeneration) {
        _set(queue, ListState.success(entries, hasReachedEnd: true));
      }
    } on AppError catch (error) {
      if (generation == _queueGeneration) {
        _set(queue, ListState.error(error, queue.value.data));
      }
    }
  }

  /// Shows a queue that came with a button's answer, newer than any read in
  /// flight.
  void _showQueue(List<QueueEntry> entries) {
    _queueGeneration++;
    _set(queue, ListState.success(entries, hasReachedEnd: true));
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
