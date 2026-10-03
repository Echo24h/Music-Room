import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/core/widgets/playlist_cover.dart';
import 'package:app/core/widgets/search_field.dart';
import 'package:app/features/event/presentation/live_event_error_messages.dart';
import 'package:app/features/music/song/data/song_search_source.dart';
import 'package:app/features/music/song/presentation/stores/song_search_store.dart';

/// What adds a song to the queue: LiveEventStore.suggest, passed in so the
/// sheet does not depend on the store. Throws [AppError].
typedef SuggestTrack = Future<void> Function(EventTrack track);

/// Opens the "suggest a song" search from the bottom of the screen, already
/// searching [initialQuery] when there is one (the vote page's "Search Deezer
/// for ..."). [queue] and [playback] are the live screen's: a result already
/// queued or playing is marked, and cannot be sent again.
Future<void> showSuggestSongSheet(
  BuildContext context, {
  required SongSearchApi search,
  required SuggestTrack suggest,
  required ValueListenable<ListState<QueueEntry>> queue,
  required ValueListenable<ItemState<EventPlayback>> playback,
  String initialQuery = '',
}) {
  return showModalBottomSheet<void>(
    context: context,
    // Tall, and above the keyboard: the results need the room.
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => SuggestSongSheet(
      search: search,
      suggest: suggest,
      queue: queue,
      playback: playback,
      initialQuery: initialQuery,
    ),
  );
}

/// A Deezer search with a + on each result.
///
/// Stays open after a suggestion, so a guest can add several songs; the
/// added one turns into "In the queue" as the queue comes back. A failure
/// shows as a line under the search field rather than a snack bar: the
/// page's snack bar would sit behind the sheet.
class SuggestSongSheet extends StatefulWidget {
  final SongSearchApi search;
  final SuggestTrack suggest;
  final ValueListenable<ListState<QueueEntry>> queue;
  final ValueListenable<ItemState<EventPlayback>> playback;
  final String initialQuery;

  const SuggestSongSheet({
    super.key,
    required this.search,
    required this.suggest,
    required this.queue,
    required this.playback,
    this.initialQuery = '',
  });

  @override
  State<SuggestSongSheet> createState() => _SuggestSongSheetState();
}

class _SuggestSongSheetState extends State<SuggestSongSheet> {
  late final SongSearchStore _store = SongSearchStore(widget.search);
  final _field = TextEditingController();

  /// The song being sent; every + waits for it.
  int? _sending;
  String? _error;

  @override
  void initState() {
    super.initState();
    final query = widget.initialQuery.trim();
    if (query.isNotEmpty) {
      _field.text = query;
      // Typed already, on the vote page: no pause to wait for.
      _store
        ..search(query)
        ..retry();
    }
  }

  @override
  void dispose() {
    _store.stop();
    _field.dispose();
    super.dispose();
  }

  void _typed(String text) {
    if (_error != null) {
      setState(() => _error = null);
    }
    _store.search(text);
  }

  Future<void> _suggest(EventTrack track) async {
    if (_sending != null) {
      return;
    }
    setState(() {
      _sending = track.deezerId;
      _error = null;
    });
    try {
      await widget.suggest(track);
    } on AppError catch (error) {
      if (mounted) {
        setState(() => _error = suggestErrorMessage(error));
      }
    } finally {
      if (mounted) {
        setState(() => _sending = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final error = _error;
    return FractionallySizedBox(
      heightFactor: 0.9,
      child: Padding(
        // The keyboard covers the bottom of the sheet otherwise.
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text('Suggest a song', style: theme.textTheme.titleLarge),
            ),
            SearchField(
              controller: _field,
              onChanged: _typed,
              hintText: 'Search Deezer',
              autofocus: widget.initialQuery.isEmpty,
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(error, style: TextStyle(color: theme.colorScheme.error)),
              ),
            Expanded(
              child: ValueListenableBuilder<ListState<EventTrack>>(
                valueListenable: _store.results,
                builder: (context, state, _) => _results(context, state),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Text(
                'New songs start with no votes.',
                style: muted,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _results(BuildContext context, ListState<EventTrack> state) {
    if (_store.query.isEmpty) {
      return const _Message('Search Deezer for a song to add to the queue.');
    }
    final found = state.data;
    if (found == null) {
      if (state.hasError) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('The search failed.'),
              const SizedBox(height: 8),
              TextButton(onPressed: _store.retry, child: const Text('Retry')),
            ],
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }
    if (found.isEmpty) {
      return _Message('No song matches "${_store.resultsQuery}".');
    }
    // What is queued or playing, read live: a song turns into "In the queue"
    // as soon as its suggestion's answer lands, and another guest's
    // suggestion shows at the next poll.
    return ListenableBuilder(
      listenable: Listenable.merge([widget.queue, widget.playback]),
      builder: (context, _) {
        final queued = {
          for (final e in widget.queue.value.data ?? const <QueueEntry>[]) e.track.deezerId
        };
        final playing = widget.playback.value.data?.track?.deezerId;
        return ListView.builder(
          itemCount: found.length,
          itemBuilder: (context, i) {
            final track = found[i];
            final id = track.deezerId;
            return _ResultTile(
              track: track,
              status: id == 0
                  ? null
                  : id == playing
                      ? 'Playing now'
                      : queued.contains(id)
                          ? 'In the queue'
                          : null,
              sending: _sending == id,
              onSuggest: _sending != null || id == 0 ? null : () => _suggest(track),
            );
          },
        );
      },
    );
  }
}

/// One search result: cover, title, artist, and the + or why there is none.
class _ResultTile extends StatelessWidget {
  final EventTrack track;

  /// "In the queue" or "Playing now": already there, so no +.
  final String? status;

  /// This song's suggestion is in flight.
  final bool sending;
  final VoidCallback? onSuggest;

  const _ResultTile({
    required this.track,
    required this.status,
    required this.sending,
    required this.onSuggest,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = this.status;
    final Widget trailing;
    if (status != null) {
      trailing = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(status,
              style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
          const SizedBox(width: 8),
          Icon(Icons.check_circle, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
        ],
      );
    } else if (sending) {
      trailing = const Padding(
        padding: EdgeInsets.all(12),
        child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
      );
    } else {
      trailing = IconButton(
        tooltip: 'Suggest',
        onPressed: onSuggest,
        icon: const Icon(Icons.add_circle_outline),
      );
    }
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox.square(
          dimension: 48,
          child: PlaylistCover(url: track.coverUrl, iconSize: 24),
        ),
      ),
      title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(track.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: trailing,
    );
  }
}

class _Message extends StatelessWidget {
  final String text;

  const _Message(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }
}
