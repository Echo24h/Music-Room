import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/core/widgets/playlist_cover.dart';
import 'package:app/core/widgets/search_field.dart';
import 'package:app/features/event/presentation/widgets/event_player.dart';

/// The vote page of a live event: what plays, then the queue with a ballot
/// button on each song.
///
/// Two parts:
/// - the "Now playing" banner, fixed at the top. Outside the scroll view
///   rather than a pinned sliver: a [SliverFloatingHeader] slides in at the
///   top of the viewport whatever is pinned there, so it would come back
///   hidden under the banner;
/// - under it, one scroll view: the search, floating — it scrolls away with
///   the list and slides back in, over the songs, as soon as the user scrolls
///   up, wherever they are in the list. Frosted (a blur behind a see-through
///   fill), so the songs stay visible as they pass under it — and the songs.
///
/// The search filters the songs already on screen, on each keystroke: there
/// is no request to save, so none of the 300 ms wait the server searches use.
///
/// The button never says "Vote": the ballot icon carries it, and screen
/// readers get the words through its semantic label.
///
/// Adding a song is the page's floating + ([onSuggest] with no text); a
/// search of the queue that finds nothing offers to look the same words up
/// on Deezer ([onSuggest] with them).
class VoteView extends StatefulWidget {
  final ValueListenable<ItemState<EventPlayback>> playback;
  final ValueListenable<ListState<QueueEntry>> queue;

  /// A vote is in flight: every button waits for it.
  final bool busy;
  final ValueChanged<QueueEntry> onVote;
  final Future<void> Function() onRefresh;

  /// Opens the suggest sheet, searching the given text.
  final ValueChanged<String> onSuggest;

  /// Whether this app is the event's speaker (the person in control). When
  /// it is not, the banner says the sound plays on the host's device, so a
  /// guest hearing nothing does not think the app is broken.
  final bool playsHere;

  /// A parameter for tests: the progress bar runs on it.
  final DateTime Function() now;

  const VoteView({
    super.key,
    required this.playback,
    required this.queue,
    required this.busy,
    required this.onVote,
    required this.onRefresh,
    required this.onSuggest,
    this.playsHere = false,
    this.now = DateTime.now,
  });

  @override
  State<VoteView> createState() => _VoteViewState();
}

class _VoteViewState extends State<VoteView> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(QueueEntry entry) {
    if (_query.isEmpty) {
      return true;
    }
    return entry.track.title.toLowerCase().contains(_query) ||
        entry.track.artist.toLowerCase().contains(_query);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ValueListenableBuilder(
          valueListenable: widget.playback,
          builder: (context, state, _) =>
              _NowPlayingBanner(playback: state.data, playsHere: widget.playsHere, now: widget.now),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: widget.onRefresh,
            child: CustomScrollView(
              // A short queue still pulls to refresh, and still scrolls the
              // search away.
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverFloatingHeader(
                  child: _FrostedSearch(
                    controller: _search,
                    onChanged: (text) => setState(() => _query = text.trim().toLowerCase()),
                  ),
                ),
                ValueListenableBuilder<ListState<QueueEntry>>(
                  valueListenable: widget.queue,
                  builder: (context, state, _) => _songs(context, state),
                ),
                // Room for the page's floating +, so it never hides the last
                // song's ballot.
                const SliverToBoxAdapter(child: SizedBox(height: 88)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _songs(BuildContext context, ListState<QueueEntry> state) {
    final entries = state.data;
    if (entries == null) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: state.hasError
                ? const Text('The queue could not be loaded. Pull to retry.')
                : const CircularProgressIndicator(),
          ),
        ),
      );
    }
    final shown = entries.where(_matches).toList();
    if (shown.isEmpty) {
      final typed = _search.text.trim();
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Text(
                entries.isEmpty
                    ? 'Nothing queued yet. Add a song with +.'
                    : 'No song matches "$typed".',
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              if (entries.isNotEmpty) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => widget.onSuggest(typed),
                  child: Text('Search Deezer for "$typed"'),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return SliverList.builder(
      itemCount: shown.length,
      itemBuilder: (context, i) => VoteTile(
        // Keyed by song: the list reorders as the votes come in.
        key: ValueKey(shown[i].publicId),
        entry: shown[i],
        onVote: widget.busy || shown[i].viewerHasVoted ? null : () => widget.onVote(shown[i]),
      ),
    );
  }
}

/// The song playing, small: cover, title and artist, and where it is.
class _NowPlayingBanner extends StatelessWidget {
  final EventPlayback? playback;
  final bool playsHere;
  final DateTime Function() now;

  const _NowPlayingBanner({required this.playback, required this.playsHere, required this.now});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final playback = this.playback;
    final track = playback?.track;
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Material(
      color: theme.colorScheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'NOW PLAYING',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox.square(
                    dimension: 56,
                    child: PlaylistCover(url: track?.coverUrl, iconSize: 28),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        track?.title ?? 'Nothing is playing yet',
                        style: theme.textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        // Nothing starts on its own: the host's play does.
                        track?.artist ??
                            (playsHere
                                ? 'Press play to start the most-voted song'
                                : 'Waiting for the host to press play'),
                        style: muted,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (playback != null && track != null) ...[
              const SizedBox(height: 8),
              PlaybackBar(playback: playback, now: now),
              if (!playsHere) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.volume_up_outlined, size: 16, color: muted?.color),
                    const SizedBox(width: 6),
                    Text("Playing on the host's device",
                        style: theme.textTheme.bodySmall?.copyWith(color: muted?.color)),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// The search box on frosted glass.
class _FrostedSearch extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _FrostedSearch({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    // ClipRect bounds the blur to the header; without it the filter applies
    // to everything painted under it up to the screen's edge.
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: ColoredBox(
          color: surface.withValues(alpha: 0.72),
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Material(
              type: MaterialType.transparency,
              child: SearchField(
                controller: controller,
                onChanged: onChanged,
                hintText: 'Search this queue',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One song in the queue: cover, title, artist, its votes and the ballot
/// button. [onVote] null disables the button: already voted (there is no
/// un-vote), or a vote in flight.
class VoteTile extends StatelessWidget {
  final QueueEntry entry;
  final VoidCallback? onVote;

  const VoteTile({super.key, required this.entry, required this.onVote});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final voted = entry.viewerHasVoted;
    final votes = entry.voteCount;
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox.square(
          dimension: 48,
          child: PlaylistCover(url: entry.track.coverUrl, iconSize: 24),
        ),
      ),
      title: Text(entry.track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(entry.track.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$votes',
            style: theme.textTheme.titleMedium?.copyWith(
              color: voted ? theme.colorScheme.primary : null,
            ),
            semanticsLabel: votes == 1 ? '1 vote' : '$votes votes',
          ),
          IconButton(
            onPressed: onVote,
            // Voted is final, so the button is disabled then, but it keeps
            // the colour that says "yours".
            disabledColor: voted ? theme.colorScheme.primary : null,
            icon: Icon(
              voted ? Icons.how_to_vote : Icons.how_to_vote_outlined,
              semanticLabel:
                  voted ? 'You voted for ${entry.track.title}' : 'Vote for ${entry.track.title}',
            ),
          ),
        ],
      ),
    );
  }
}
