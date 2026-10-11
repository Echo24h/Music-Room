import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:chihuahua/chihuahua.dart';

import 'package:fixnum/fixnum.dart';
import 'package:app/core/database/database.dart' hide Event;
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/core/widgets/busy_state.dart';
import 'package:app/services/auth/stores/session_store.dart';
import 'package:app/aggregates/event/domain/event.dart';
import 'package:app/gen/music_room/v1/services/event/drift_event_persistence.dart';
import 'package:app/gen/music_room/v1/services/event/event.dart';
import 'package:app/gen/music_room/v1/services/event/event_repository.dart';
import 'package:app/aggregates/event/presentation/widgets/live_event_error_messages.dart';
import 'package:app/aggregates/event/presentation/stores/live_event_store.dart';
import 'package:app/aggregates/event/presentation/widgets/event_player.dart';
import 'package:app/aggregates/event/presentation/widgets/suggest_song_sheet.dart';
import 'package:app/aggregates/event/presentation/widgets/up_next_list.dart';
import 'package:hydration/hydration.dart';
import 'package:app/aggregates/event/presentation/widgets/vote_view.dart';
import 'package:app/services/catalog/catalog_service.dart';

/// The screen of a running event (`/events/:id/live`, which [eventPathFor]
/// opens for an event in its current phase).
///
/// Members see the vote page ([VoteView]): what plays, and the queue with a
/// ballot button on each song, plus a floating + that opens a Deezer search
/// to add songs to it ([showSuggestSongSheet]). The person in control (the host, for now: docs/todo.md §4.3) can switch
/// between that and the player, whose buttons drive the event's playback; the
/// music keeps playing from their app whichever view is shown, since the
/// store, not the view, holds the speaker.
@HydratedRoute()
@RequireDatabaseFields({
  EventViewField.status,
  EventViewField.currentTrackId,
  EventViewField.positionMs,
  EventViewField.voteLicense,
  QueueEntryViewField.voteCount,
})
class LiveEventPage extends StatefulWidget implements HasEntityId {
  final String publicId;

  @override
  String get entityId => publicId;

  /// A parameter for tests: the playhead and the progress bar run on it.
  final DateTime Function() now;

  /// A parameter for tests, which have no audio plugin. Defaults to just_audio.
  final AudioOutput Function()? audio;

  /// A parameter for tests: how often the queue and the playback are read
  /// again ([LiveEventStore.pollEvery]).
  final Duration pollEvery;

  const LiveEventPage({
    super.key,
    required this.publicId,
    this.now = DateTime.now,
    this.audio,
    this.pollEvery = const Duration(seconds: 5),
  });

  @override
  State<LiveEventPage> createState() => _LiveEventPageState();
}

enum _View { vote, player }

class _LiveEventPageState extends State<LiveEventPage> with BusyState<LiveEventPage> {
  LiveEventStore? _store;
  EventRepository<EventBase>? _repo;

  /// The person in control lands on the player: that is what they came for.
  _View _view = _View.player;

  @override
  void initState() {
    super.initState();
    _initStore();
  }

  Future<void> _initStore() async {
    final user = (context.read<SessionStore>().state.value as SignedIn).user;
    final chihuahua = context.read<ChihuahuaClient>();
    final clockManager = context.read<LocalClockManager?>() ??
        LocalClockManager(clientId: user.publicId, initialClock: Int64.ZERO);
    final db = DriftEventPersistenceAdapter(
      context.read<AppDatabase?>() ?? AppDatabase(),
    );

    final repo = context.read<EventRepository<EventBase>?>() ??
        EventRepository<EventBase>(
          db: db,
          client: chihuahua,
          clockManager: clockManager,
          aggregateFactory: ({required snapshot, required clockManager}) =>
              Event.fromPersistence(
            snapshot: snapshot,
            clockManager: clockManager,
          ),
        );
    _repo = repo;

    final editor = await repo.mount(widget.publicId);
    if (!mounted) return;

    final store = LiveEventStore(
      editor: editor,
      userPublicId: user.publicId,
      audio: widget.audio,
      now: widget.now,
    );
    setState(() {
      _store = store;
    });
    await store.start();
  }

  @override
  void dispose() {
    _store?.stop();
    _repo?.unmount(widget.publicId);
    super.dispose();
  }

  Future<void> _press(Future<void> Function() action, PlaybackAction kind) =>
      run(action, message: (error) => playbackErrorMessage(error, kind));

  Future<void> _vote(QueueEntry entry) => run(() => _store!.vote(entry), message: voteErrorMessage);

  Future<void> _openSuggest([String query = '']) => showSuggestSongSheet(
        context,
        search: context.read<CatalogService?>() ?? CatalogService(context.read<ChihuahuaClient>()),
        suggest: _store!.suggest,
        queue: _store!.queue,
        playback: _store!.playback,
        initialQuery: query,
      );

  Widget _voteView() => VoteView(
        playback: _store!.playback,
        queue: _store!.queue,
        busy: busy,
        onVote: _vote,
        onRefresh: _store!.refresh,
        onSuggest: _openSuggest,
        now: widget.now,
      );

  /// Whether the vote page is what the screen shows: always for a member,
  /// on the Vote tab for the person in control.
  bool get _showsVoteView =>
      _store != null &&
      _store!.playback.value.hasData &&
      (!_store!.canControl.value || _view == _View.vote);

  @override
  Widget build(BuildContext context) {
    final store = _store;
    if (store == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: ValueListenableBuilder(
          valueListenable: store.event,
          builder: (context, state, _) => Text(state.data?.name ?? 'Live event'),
        ),
      ),
      // The suggest button belongs to the vote page; the player has no use
      // for it.
      floatingActionButton: ListenableBuilder(
        listenable: Listenable.merge([store.canControl, store.playback]),
        builder: (context, _) => _showsVoteView
            ? FloatingActionButton(
                tooltip: 'Suggest a song',
                onPressed: _openSuggest,
                child: const Icon(Icons.add),
              )
            : const SizedBox.shrink(),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([store.canControl, store.playback]),
        builder: (context, _) {
          final playback = store.playback.value;
          // Until the first answer, it is not known whether this user sees the
          // player at all.
          if (!playback.hasData) {
            return playback.hasError
                ? _LoadFailed(onRetry: store.refresh)
                : const Center(child: CircularProgressIndicator());
          }
          if (!store.canControl.value) {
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
      ),
    );
  }

  Widget _playerView(EventPlayback playback) {
    final store = _store!;
    final hasTrack = playback.track != null;
    // One command at a time; the restart and seek need a song to act on.
    return RefreshIndicator(
      onRefresh: store.refresh,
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
                : (to) => _press(() => store.seek(to), PlaybackAction.seek),
          ),
          const SizedBox(height: 8),
          PlaybackControls(
            isPlaying: playback.isPlaying,
            onPrevious:
                busy || !hasTrack ? null : () => _press(store.previous, PlaybackAction.seek),
            onPlayPause: busy ? null : () => _press(store.togglePlay, PlaybackAction.playPause),
            onNext: busy ? null : () => _press(store.next, PlaybackAction.next),
          ),
          const SizedBox(height: 24),
          Text('Up next', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ValueListenableBuilder(
            valueListenable: store.queue,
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
