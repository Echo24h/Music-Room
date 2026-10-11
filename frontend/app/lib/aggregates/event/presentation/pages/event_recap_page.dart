import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:app/core/models/event/event_details.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/core/widgets/playlist_cover.dart';
import 'package:app/core/widgets/user_avatar.dart';
import 'package:app/services/auth/stores/session_store.dart';
import 'package:chihuahua/chihuahua.dart';
import 'package:app/aggregates/event/presentation/stores/event_recap_store.dart';
import 'package:app/aggregates/event/presentation/widgets/event_info.dart';

import 'package:hydration/hydration.dart';
import 'package:app/core/database/database.dart' hide Event;

/// The recap of a past event (`/events/:id/recap`, which [eventPathFor] opens
/// once an event is over): its numbers, its highlights, and every song it
/// played, in order. Read-only.
@HydratedRoute()
@RequireDatabaseFields({
  EventViewField.status,
  EventViewField.currentTrackId,
  EventViewField.positionMs,
})
class EventRecapPage extends StatefulWidget implements HasEntityId {
  final String publicId;

  @override
  String get entityId => publicId;

  /// A parameter for tests: decides whether the event shows as ended.
  final DateTime Function() now;

  const EventRecapPage({super.key, required this.publicId, this.now = DateTime.now});

  @override
  State<EventRecapPage> createState() => _EventRecapPageState();
}

class _EventRecapPageState extends State<EventRecapPage> {
  late final EventRecapStore _store;

  @override
  void initState() {
    super.initState();
    // The router only lets a signed-in user reach this page.
    final user = (context.read<SessionStore>().state.value as SignedIn).user;
    _store = EventRecapStore(context.read<ChihuahuaClient>(), widget.publicId, user.publicId)..start();
  }

  @override
  void dispose() {
    _store.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ValueListenableBuilder(
          valueListenable: _store.event,
          builder: (context, state, _) => Text(state.data?.name ?? 'Event recap'),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: _store.event,
        builder: (context, state, _) {
          final event = state.data;
          if (event == null) {
            return state.hasError
                ? EventLoadFailed(onRetry: _store.refresh)
                : const Center(child: CircularProgressIndicator());
          }
          final ended = event.phaseAt(widget.now()) == EventPhase.past;
          return RefreshIndicator(
            onRefresh: _store.refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                EventHeader(
                  event: event,
                  badges: [
                    // The recap also opens on a running event (the info
                    // page's "See the recap" can race the clock): say so.
                    Chip(
                      avatar: Icon(ended ? Icons.flag_outlined : Icons.graphic_eq, size: 18),
                      label: Text(ended ? 'Ended' : 'Still going'),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ValueListenableBuilder(
                  valueListenable: _store.recap,
                  builder: (context, state, _) => _Recap(state: state),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Everything below the header: it comes from one call, so it loads and
/// fails as one.
class _Recap extends StatelessWidget {
  final ItemState<EventRecap> state;

  const _Recap({required this.state});

  @override
  Widget build(BuildContext context) {
    final recap = state.data;
    if (recap == null) {
      return state.hasError
          ? const EventNote('The recap could not be loaded. Pull to retry.')
          : const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            );
    }
    final played = recap.played.where((song) => !song.skipped).length;
    final mostVoted = recap.mostVoted;
    final topSuggester = recap.topSuggester;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EventStatGrid(
          stats: [
            EventStat(
              icon: Icons.music_note,
              value: '$played',
              label: played == 1 ? 'song played' : 'songs played',
            ),
            EventStat(
              icon: Icons.headphones,
              value: formatListeningTime(recap.listeningTime),
              label: 'of music',
            ),
            EventStat(
              icon: Icons.thumb_up_alt_outlined,
              value: '${recap.votesCast}',
              label: recap.votesCast == 1 ? 'vote cast' : 'votes cast',
            ),
            EventStat(
              icon: Icons.group_outlined,
              value: '${recap.participants}',
              label: recap.participants == 1 ? 'person took part' : 'people took part',
            ),
          ],
        ),
        const SizedBox(height: 8),
        EventNote('${plural(recap.songsSuggested, 'song')} suggested, '
            '${plural(recap.members, 'person', 'people')} on the guest list.'),
        if (mostVoted != null || topSuggester != null) ...[
          const EventSectionTitle('Highlights'),
          if (mostVoted != null)
            _Highlight(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox.square(
                  dimension: 56,
                  child: PlaylistCover(url: mostVoted.track.coverUrl, iconSize: 28),
                ),
              ),
              title: 'Most voted',
              subtitle: '${mostVoted.track.title} · ${mostVoted.track.artist}',
              trailing: plural(mostVoted.voteCount, 'vote'),
            ),
          if (topSuggester != null)
            _Highlight(
              leading: UserAvatar(url: null, name: topSuggester.name, radius: 28),
              title: 'Top suggester',
              subtitle: topSuggester.name,
              trailing: '${plural(topSuggester.songs, 'song')} played',
            ),
        ],
        const EventSectionTitle('What played'),
        if (recap.played.isEmpty)
          const EventNote('No music was played at this event.')
        else
          for (final song in recap.played) _PlayedTile(song: song),
      ],
    );
  }
}

class _Highlight extends StatelessWidget {
  final Widget leading;
  final String title;
  final String subtitle;
  final String trailing;

  const _Highlight({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card.filled(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(trailing, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

/// One song of "What played": when, what, who suggested it, its votes.
class _PlayedTile extends StatelessWidget {
  final PlayedSong song;

  const _PlayedTile({required this.song});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final playedAt = song.playedAt;
    final details = [
      song.track.artist,
      if (song.suggestedBy != null) 'suggested by ${song.suggestedBy}',
      if (song.skipped) 'skipped',
    ].join(' · ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox.square(
          dimension: 48,
          child: PlaylistCover(url: song.track.coverUrl, iconSize: 24),
        ),
      ),
      title: Text(song.track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(details, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (playedAt != null)
            Text(DateFormat('HH:mm').format(playedAt), style: theme.textTheme.bodySmall),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${song.voteCount}', style: theme.textTheme.titleSmall),
              const SizedBox(width: 4),
              Icon(
                Icons.thumb_up_alt_outlined,
                size: 16,
                color: muted,
                semanticLabel: song.voteCount == 1 ? 'vote' : 'votes',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
