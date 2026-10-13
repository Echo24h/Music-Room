import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hydration/hydration.dart';

import 'package:app/core/database/database.dart' hide Playlist, Event, User;
import 'package:app/core/widgets/playlist_cover.dart';
import 'package:app/globals/app_constants.dart';

/// A playlist cover served by the hydration package.
///
/// Reads the cover's on-disk path from SQLite (`playlists.cover_local_path`)
/// and shows that file through [HydratedImage]. While the file is missing it
/// asks hydration to download it and shows the network [PlaylistCover] in the
/// meantime, so there is never an empty frame. When hydration commits the
/// path, the database stream re-emits and the widget swaps to the local file.
class HydratedPlaylistCover extends StatefulWidget {
  final String playlistId;

  /// The server's cover URL or storage key (`null` when the playlist has none).
  final String? url;
  final double iconSize;

  const HydratedPlaylistCover({
    super.key,
    required this.playlistId,
    required this.url,
    this.iconSize = 48,
  });

  @override
  State<HydratedPlaylistCover> createState() => _HydratedPlaylistCoverState();
}

class _HydratedPlaylistCoverState extends State<HydratedPlaylistCover> {
  StreamSubscription<String?>? _sub;
  String? _localPath;
  bool _requested = false;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(HydratedPlaylistCover old) {
    super.didUpdateWidget(old);
    if (old.playlistId != widget.playlistId) {
      _sub?.cancel();
      _localPath = null;
      _requested = false;
      _listen();
    } else if (old.url != widget.url) {
      // A new cover was uploaded: fetch it again.
      _requested = false;
      _requestDownload();
    }
  }

  void _listen() {
    final db = context.read<AppDatabase>();
    _sub = db.watchPlaylistCoverPath(widget.playlistId).listen((path) {
      if (!mounted) return;
      setState(() => _localPath = path);
      if (path == null) _requestDownload();
    });
  }

  void _requestDownload() {
    final remote = AppConstants.resolveImageUrl(widget.url);
    if (_requested || remote == null) return;
    _requested = true;
    unawaited(
      context
          .read<Hydration>()
          .media
          .hydrateAsset(
            table: 'playlists',
            recordId: widget.playlistId,
            field: PlaylistField.cover,
            remoteUrl: remote,
            subDirectory: 'covers',
          )
          .catchError((Object _) {
        // Offline or server error: the network cover keeps showing, and the
        // next build retries.
        _requested = false;
      }),
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fallback = PlaylistCover(url: widget.url, iconSize: widget.iconSize);
    final path = _localPath;
    if (path == null) return fallback;
    return HydratedImage(
      relativePath: path,
      storage: context.read<Hydration>().media.storage,
      placeholderBuilder: (_) => fallback,
    );
  }
}
