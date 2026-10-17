import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:app/core/location/position_source.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/core/widgets/busy_state.dart';
import 'package:app/globals/app_router.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/features/event/data/event_audio_output.dart';
import 'package:app/features/event/data/event_source.dart';
import 'package:app/features/event/presentation/live_event_error_messages.dart';
import 'package:app/features/event/presentation/stores/live_event_store.dart';
import 'package:app/features/event/presentation/widgets/event_info.dart';
import 'package:app/features/event/presentation/widgets/event_player.dart';
import 'package:app/features/event/presentation/widgets/event_tile.dart';
import 'package:app/features/event/presentation/widgets/suggest_song_sheet.dart';
import 'package:app/features/event/presentation/widgets/up_next_list.dart';
import 'package:app/features/event/presentation/widgets/vote_view.dart';
import 'package:app/features/music/player/song_player.dart';
import 'package:app/features/music/song/data/song_search_source.dart';

/// The screen of an event (`/events/:id`), before it starts as while it
/// runs: guests vote and suggest songs ahead of time, and the host can press
/// play whenever they like. A banner says when it starts, or when it ends.
///
/// Members see the vote page ([VoteView]): what plays, and the queue with a
/// ballot button on each song, plus a floating + that opens a Deezer search
/// to add songs to it ([showSuggestSongSheet]). The person in control (the host, for now: docs/todo.md §4.3) can switch
/// between that and the player, whose buttons drive the event's playback; the
/// music keeps playing from their app whichever view is shown, since the
/// store, not the view, holds the speaker.
class LiveEventPage extends StatefulWidget {
  final String publicId;

  /// A parameter for tests: the playhead and the progress bar run on it.
  final DateTime Function() now;

  /// A parameter for tests, which have no audio plugin. Defaults to
  /// [platformAudioOutput]: just_audio.
  final AudioOutput Function()? audio;

  /// A parameter for tests: where the phone is. Defaults to
  /// [platformPositionSource].
  final PositionSource? positions;

  const LiveEventPage({
    super.key,
    required this.publicId,
    this.now = DateTime.now,
    this.audio,
    this.positions,
  });

  @override
  State<LiveEventPage> createState() => _LiveEventPageState();
}

enum _View { vote, player }

class _LiveEventPageState extends State<LiveEventPage> with BusyState<LiveEventPage> {
  late final LiveEventStore _store;

  /// The person in control lands on the player: that is what they came for.
  _View _view = _View.player;

  @override
  void initState() {
    super.initState();
    // The router only lets a signed-in user reach this page.
    final user = (context.read<SessionStore>().state.value as SignedIn).user;
    // One sound at a time: the event's speaker takes over from a playlist
    // song playing on this device. Nullable: tests provide no SongPlayer.
    context.read<SongPlayer?>()?.pause();
    _store = LiveEventStore(
      context.read<LiveEventApi>(),
      widget.publicId,
      user.publicId,
      audio: widget.audio,
      positions: widget.positions,
      now: widget.now,
    )..start();
  }

  @override
  void dispose() {
    _store.stop();
    super.dispose();
  }

  Future<void> _press(Future<void> Function() action, PlaybackAction kind) =>
      run(action, message: (error) => playbackErrorMessage(error, kind));

  Future<void> _vote(QueueEntry entry) => run(() => _store.vote(entry), message: voteErrorMessage);

  Future<void> _openSuggest([String query = '']) => showSuggestSongSheet(
        context,
        search: context.read<SongSearchApi>(),
        suggest: _store.suggest,
        queue: _store.queue,
        playback: _store.playback,
        initialQuery: query,
      );

  Widget _voteView() => VoteView(
        playback: _store.playback,
        queue: _store.queue,
        busy: busy,
        onVote: _vote,
        onRefresh: _store.refresh,
        onSuggest: _openSuggest,
        // The person in control is the speaker (LiveEventStore._showPlayback).
        playsHere: _store.canControl.value,
        now: widget.now,
      );

  /// Whether the vote page is what the screen shows: always for a member,
  /// on the Vote tab for the person in control.
  bool get _showsVoteView =>
      _store.playback.value.hasData && (!_store.canControl.value || _view == _View.vote);

  /// Who can find it, who can vote, its people. Closes this page too when the
  /// event was ended there.
  Future<void> _openSettings() async {
    final ended = await context.push<bool>(eventSettingsPath(widget.publicId));
    if ((ended ?? false) && mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ValueListenableBuilder(
          valueListenable: _store.event,
          builder: (context, state, _) => Text(state.data?.name ?? 'Live event'),
        ),
        actions: [
          IconButton(
            tooltip: 'Event settings',
            icon: const Icon(Icons.tune),
            onPressed: _openSettings,
          ),
        ],
      ),
      // The suggest button belongs to the vote page; the player has no use
      // for it.
      floatingActionButton: ListenableBuilder(
        listenable: Listenable.merge([_store.canControl, _store.playback]),
        builder: (context, _) => _showsVoteView
            ? FloatingActionButton(
                tooltip: 'Suggest a song',
                onPressed: _openSuggest,
                child: const Icon(Icons.add),
              )
            : const SizedBox.shrink(),
      ),
      body: Column(
        children: [
          ValueListenableBuilder(
            valueListenable: _store.event,
            builder: (context, state, _) {
              final event = state.data;
              return event == null
                  ? const SizedBox.shrink()
                  : _StartsBanner(event: event, now: widget.now);
            },
          ),
          Expanded(child: _content()),
        ],
      ),
    );
  }

  Widget _content() {
    return ListenableBuilder(
      listenable: Listenable.merge([_store.canControl, _store.playback]),
      builder: (context, _) {
        final playback = _store.playback.value;
        // Until the first answer, it is not known whether this user sees the
        // player at all.
        if (!playback.hasData) {
          return playback.hasError
              ? _LoadFailed(onRetry: _store.refresh)
              : const Center(child: CircularProgressIndicator());
        }
        if (!_store.canControl.value) {
          return _voteView();
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: SegmentedButton<_View>(
                segments: const [
                  ButtonSegment(
                    value: _View.vote,
                    icon: Icon(Icons.how_to_vote_outlined),
                    label: Text('Vote'),
                  ),
                  ButtonSegment(
                    value: _View.player,
                    icon: Icon(Icons.play_circle_outline),
                    label: Text('Player'),
                  ),
                ],
                selected: {_view},
                onSelectionChanged: (picked) => setState(() => _view = picked.single),
              ),
            ),
            Expanded(
              child: switch (_view) {
                _View.vote => _voteView(),
                _View.player => _playerView(playback.data!),
              },
            ),
          ],
        );
      },
    );
  }

  Widget _playerView(EventPlayback playback) {
    final hasTrack = playback.track != null;
    // One command at a time; the restart and seek need a song to act on.
    return RefreshIndicator(
      onRefresh: _store.refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        children: [
          PlayingTrackCard(track: playback.track),
          const SizedBox(height: 16),
          PlaybackProgress(
            playback: playback,
            now: widget.now,
            onSeek: busy || !hasTrack
                ? null
                : (to) => _press(() => _store.seek(to), PlaybackAction.seek),
          ),
          const SizedBox(height: 8),
          PlaybackControls(
            isPlaying: playback.isPlaying,
            onPrevious:
                busy || !hasTrack ? null : () => _press(_store.previous, PlaybackAction.seek),
            onPlayPause: busy ? null : () => _press(_store.togglePlay, PlaybackAction.playPause),
            onNext: busy ? null : () => _press(_store.next, PlaybackAction.next),
          ),
          const SizedBox(height: 24),
          Text('Up next', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ValueListenableBuilder(
            valueListenable: _store.queue,
            builder: (context, state, _) => _UpNext(state: state),
          ),
        ],
      ),
    );
  }
}

/// The queue under the player, or why it is not there.
class _UpNext extends StatelessWidget {
  final ListState<QueueEntry> state;

  const _UpNext({required this.state});

  @override
  Widget build(BuildContext context) {
    final entries = state.data;
    if (entries == null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: state.hasError
              ? const Text('The queue could not be loaded. Pull to retry.')
              : const CircularProgressIndicator(),
        ),
      );
    }
    if (entries.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          'Nothing queued. Songs suggested by the guests show up here.',
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      );
    }
    return Column(children: [for (final entry in entries) UpNextTile(entry: entry)]);
  }
}

/// When the event starts, while it has not; when it ends, while it runs;
/// that it is over, once it is. Ticks every minute so the countdown moves on.
class _StartsBanner extends StatefulWidget {
  final EventSummary event;
  final DateTime Function() now;

  const _StartsBanner({required this.event, required this.now});

  @override
  State<_StartsBanner> createState() => _StartsBannerState();
}

class _StartsBannerState extends State<_StartsBanner> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final now = widget.now();
    final starts = event.startsAt;
    final ends = event.endsAt;
    final String title;
    switch (event.phaseAt(now)) {
      case EventPhase.current:
        title = switch (ends) {
          null => 'Happening now',
          // Still playing: a party goes on until the host ends it.
          _ when !ends.isAfter(now) => 'Past its end time',
          _ => 'Ends in ${formatCountdown(ends.difference(now))}',
        };
      case EventPhase.upcoming:
        // Every event has times (CreateEvent requires them).
        if (starts == null) {
          return const SizedBox.shrink();
        }
        title = 'Starts in ${formatCountdown(starts.difference(now))}';
      case EventPhase.past:
        title = 'This event has ended';
    }
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.primaryContainer,
      child: ListTile(
        leading: Icon(Icons.schedule, color: scheme.onPrimaryContainer),
        title: Text(title, style: TextStyle(color: scheme.onPrimaryContainer)),
        subtitle: Text(
          EventTile.dates(event, now),
          style: TextStyle(color: scheme.onPrimaryContainer),
        ),
      ),
    );
  }
}

class _LoadFailed extends StatelessWidget {
  final Future<void> Function() onRetry;

  const _LoadFailed({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('This event could not be loaded.'),
          const SizedBox(height: 12),
          FilledButton.tonal(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
