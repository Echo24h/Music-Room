import 'package:flutter/material.dart';

import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/widgets/playlist_cover.dart';

/// One row of the "Up next" list: the song and its votes, with the ballot
/// icon the vote page uses (VoteTile). Read-only — voting is the vote page's
/// job.
class UpNextTile extends StatelessWidget {
  final QueueEntry entry;

  const UpNextTile({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
          Text('$votes', style: theme.textTheme.titleMedium),
          const SizedBox(width: 4),
          Icon(
            Icons.how_to_vote_outlined,
            size: 18,
            color: theme.colorScheme.onSurfaceVariant,
            semanticLabel: votes == 1 ? 'vote' : 'votes',
          ),
        ],
      ),
    );
  }
}
