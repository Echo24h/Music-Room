import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/widgets/playlist_cover.dart';
import 'package:app/features/event/presentation/widgets/event_player.dart';
import 'package:app/features/music/player/song_player.dart';
import 'package:app/pages/main_app_bar.dart';

/// The Player tab: the playlist song playing on this device ([SongPlayer]),
/// with a seek bar and previous / play-pause / next. Same widgets as the
/// event player.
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
                  const SizedBox(height: 16),
                  // The playhead as of now; the bar moves it on by itself
                  // while the song plays.
                  PlaybackProgress(
                    playback: EventPlayback(
                      track: track,
                      isPaused: !player.playing,
                      position: player.position,
                      updatedAt: DateTime.now(),
                    ),
                    onSeek: player.seek,
                  ),
                  const SizedBox(height: 8),
                  PlaybackControls(
                    isPlaying: player.playing,
                    onPrevious: player.previous,
                    onPlayPause: player.toggle,
                    onNext: player.hasNext ? player.next : null,
                  ),
                ],
              ),
            ),
    );
  }
}
