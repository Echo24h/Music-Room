import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:app/core/widgets/playlist_cover.dart';
import 'package:app/features/music/player/song_player.dart';
import 'package:app/pages/main_app_bar.dart';

/// The Player tab: the song last tapped in a playlist ([SongPlayer]), with
/// play / pause.
class PlayerPage extends StatelessWidget {
  const PlayerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<SongPlayer>();
    final track = player.current;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Scaffold(
      appBar: const MainAppBar(),
      body: track == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text('Tap a song in a playlist to play it.', textAlign: TextAlign.center, style: muted),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox.square(dimension: 240, child: PlaylistCover(url: track.coverUrl)),
                  ),
                  const SizedBox(height: 24),
                  Text(track.title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
                  const SizedBox(height: 4),
                  Text(track.artist, style: muted, textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  IconButton.filled(
                    iconSize: 48,
                    tooltip: player.playing ? 'Pause' : 'Play',
                    onPressed: player.toggle,
                    icon: Icon(player.playing ? Icons.pause : Icons.play_arrow),
                  ),
                ],
              ),
            ),
    );
  }
}
