import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:app/core/models/playlist/library_playlist.dart';
import 'package:app/core/widgets/playlist_cover.dart';
import 'package:app/core/router/app_router.dart';

/// One row of the Playlists tab: the cover, the name, and how the user
/// relates to it with its editor and song counts. Opens the playlist.
class LibraryPlaylistTile extends StatelessWidget {
  final LibraryPlaylist playlist;

  static const coverSize = 56.0;

  const LibraryPlaylistTile({super.key, required this.playlist});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SizedBox.square(
          dimension: coverSize,
          child: PlaylistCover(url: playlist.coverUrl, iconSize: 24),
        ),
      ),
      title: Text(playlist.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(playlist.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: () => context.push(playlistPath(playlist.publicId)),
    );
  }
}
