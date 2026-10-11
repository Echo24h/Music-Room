import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/models/playlist/playlist_details.dart';
import 'package:app/core/models/playlist/playlist_settings.dart';
import 'package:app/core/widgets/playlist_cover.dart';
import 'package:app/services/auth/stores/session_store.dart';
import 'package:app/aggregates/event/presentation/widgets/event_info.dart';
import 'package:chihuahua/chihuahua.dart';
import 'package:app/core/database/database.dart' hide Playlist;
import 'package:app/gen/music_room/v1/services/playlist/drift_playlist_persistence.dart';
import 'package:fixnum/fixnum.dart';
import 'package:app/aggregates/playlist/domain/playlist.dart';
import 'package:app/gen/music_room/v1/services/playlist/playlist.dart';
import 'package:app/gen/music_room/v1/services/playlist/playlist_repository.dart';
import 'package:app/aggregates/playlist/presentation/widgets/playlist_error_messages.dart';
import 'package:app/aggregates/playlist/presentation/stores/playlist_editor_store.dart';
import 'package:hydration/hydration.dart';
import 'package:app/services/catalog/catalog_service.dart';
import 'package:app/services/catalog/widgets/song_search_sheet.dart';

/// One playlist (`/playlists/:id`): its songs in order, and for those who
/// may edit it, a + that opens a Deezer search to add songs, a handle on each
/// row to drag it elsewhere, and a swipe to remove it.
///
/// Others may be editing it at the same time; the store reads it again every
/// few seconds and after each edit ([PlaylistEditorStore]). A song already in
/// the playlist can be added again (a playlist may hold it twice), but only
/// after the user says so: the server refuses it first, and the page asks.
@HydratedRoute()
@RequireDatabaseFields({
  PlaylistViewField.title,
  PlaylistViewField.visibility,
  PlaylistViewField.editLicense,
  TrackViewField.title,
  TrackViewField.artist,
})
class PlaylistDetailPage extends StatefulWidget implements HasEntityId {
  final String publicId;

  @override
  String get entityId => publicId;

  /// A parameter for tests: how often the playlist is read again
  /// ([PlaylistEditorStore.pollEvery]).
  final Duration pollEvery;

  const PlaylistDetailPage({
    super.key,
    required this.publicId,
    this.pollEvery = const Duration(seconds: 5),
  });

  @override
  State<PlaylistDetailPage> createState() => _PlaylistDetailPageState();
}

class _PlaylistDetailPageState extends State<PlaylistDetailPage> {
  PlaylistEditorStore? _store;
  PlaylistRepository<PlaylistBase>? _repo;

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
    AppDatabase? rawDb;
    try {
      rawDb = context.read<AppDatabase?>();
    } catch (_) {
      try {
        rawDb = context.read<AppDatabase>();
      } catch (_) {}
    }

    final db = DriftPlaylistPersistenceAdapter(
      rawDb ?? AppDatabase(),
    );

    final repo = context.read<PlaylistRepository<PlaylistBase>?>() ??
        PlaylistRepository<PlaylistBase>(
          db: db,
          client: chihuahua,
          clockManager: clockManager,
          aggregateFactory: ({required snapshot, required clockManager}) =>
              Playlist.fromPersistence(
            snapshot: snapshot,
            clockManager: clockManager,
          ),
        );
    _repo = repo;

    final editor = await repo.mount(widget.publicId);
    if (!mounted) return;

    final store = PlaylistEditorStore(
      editor: editor,
      clockManager: clockManager,
      userPublicId: user.publicId,
      db: rawDb,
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

  void _showMessage(String text, {bool error = false}) {
    if (!mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(text),
      backgroundColor: error ? Theme.of(context).colorScheme.error : null,
    ));
  }

  /// Runs a remove or a move. Not through BusyState: a swiped row has already
  /// left the screen, so the edit must run even while another one is in
  /// flight.
  Future<void> _edit(Future<void> Function() action, PlaylistEdit kind) async {
    try {
      await action();
    } on AppError catch (error) {
      _showMessage(playlistEditErrorMessage(error, kind), error: true);
    }
  }

  void _remove(PlaylistEntry entry) {
    final store = _store;
    if (store == null) return;
    _showMessage('Removed ${entry.track.title}');
    _edit(() => store.remove(entry), PlaylistEdit.remove);
  }

  // --- Adding: the search sheet, and the question about duplicates.

  Future<void> _openAdd() {
    final store = _store;
    if (store == null) return Future.value();
    return showSongSearchSheet(
      context,
      search: context.read<CatalogService?>() ?? CatalogService(context.read<ChihuahuaClient>()),
      add: _add,
      title: 'Add songs',
      prompt: 'Search Deezer for a song to add to this playlist.',
      errorMessage: (error) => playlistEditErrorMessage(error, PlaylistEdit.add),
      footnote: 'Songs are added at the end.',
      marksChange: store.songs,
      markOf: _markOf,
    );
  }

  /// "In playlist" on a result already there. A hint, not a refusal: the +
  /// stays, and pressing it asks whether to add it again.
  SongMark? _markOf(EventTrack track) {
    final store = _store;
    if (store == null) return null;
    final count = (store.songs.value.data ?? const [])
        .where((e) => e.track.deezerId == track.deezerId)
        .length;
    return switch (count) {
      0 => null,
      1 => (label: 'In playlist', blocksAdd: false),
      _ => (label: 'In playlist ×$count', blocksAdd: false),
    };
  }

  /// Adds [track]; if the server answers that it is already there, asks first
  /// and adds it again only on yes. The server checks under the playlist's
  /// lock, so the question also comes when someone else added the same song
  /// since the last read, or at the same moment. Any other failure is thrown
  /// for the sheet to show.
  Future<void> _add(EventTrack track) async {
    final store = _store;
    if (store == null) return;
    try {
      await store.add(track);
    } on ConflictError {
      if (!mounted) {
        return;
      }
      if (await _confirmDuplicate(track)) {
        await store.add(track, allowDuplicate: true);
      }
    }
  }

  Future<bool> _confirmDuplicate(EventTrack track) async {
    // On the root navigator (showDialog's default), so above the sheet.
    final again = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(track.title),
        content: const Text('Song already present in the playlist. Add it still?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Add it'),
          ),
        ],
      ),
    );
    return again ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final store = _store;
    if (store == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Playlist')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: ValueListenableBuilder(
          valueListenable: store.details,
          builder: (context, state, _) => Text(state.data?.name ?? 'Playlist'),
        ),
      ),
      floatingActionButton: ListenableBuilder(
        listenable: Listenable.merge([store.canEdit, store.details]),
        builder: (context, _) => store.canEdit.value && store.details.value.hasData
            ? FloatingActionButton(
                tooltip: 'Add songs',
                onPressed: _openAdd,
                child: const Icon(Icons.add),
              )
            : const SizedBox.shrink(),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([store.details, store.songs, store.canEdit]),
        builder: (context, _) {
          final details = store.details.value;
          final playlist = details.data;
          if (playlist == null) {
            return details.hasError
                ? _LoadFailed(onRetry: store.refresh)
                : const Center(child: CircularProgressIndicator());
          }
          return _songList(store, playlist, store.songs.value.data ?? const [], store.canEdit.value);
        },
      ),
    );
  }

  Widget _songList(PlaylistEditorStore store, PlaylistDetails playlist, List<PlaylistEntry> songs, bool canEdit) {
    final muted = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant);
    return RefreshIndicator(
      onRefresh: store.refresh,
      child: ReorderableListView.builder(
        // The drag handle starts a drag at once; the default long press
        // would also make every row draggable for viewers.
        buildDefaultDragHandles: false,
        // Room under the last row for the + button.
        padding: const EdgeInsets.only(bottom: 88),
        header: _Header(playlist: playlist, songs: songs, canEdit: canEdit),
        footer: songs.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  canEdit ? 'No songs yet. Add one with +.' : 'No songs yet.',
                  textAlign: TextAlign.center,
                  style: muted,
                ),
              )
            : null,
        itemCount: songs.length,
        onReorderItem: (from, to) => _edit(() => store.move(from, to), PlaylistEdit.move),
        itemBuilder: (context, i) {
          final entry = songs[i];
          final tile = _SongTile(entry: entry, index: i, canEdit: canEdit);
          if (!canEdit) {
            return KeyedSubtree(key: ValueKey(entry.id), child: tile);
          }
          return Dismissible(
            key: ValueKey(entry.id),
            direction: DismissDirection.endToStart,
            background: const _RemoveBackground(),
            onDismissed: (_) => _remove(entry),
            child: tile,
          );
        },
      ),
    );
  }
}

/// Cover, name, who may see and edit it, and how long it is.
class _Header extends StatelessWidget {
  final PlaylistDetails playlist;

  /// As shown, so the count follows a swipe before the server answers.
  final List<PlaylistEntry> songs;
  final bool canEdit;

  const _Header({required this.playlist, required this.songs, required this.canEdit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final length = songs.fold(Duration.zero, (sum, e) => sum + e.track.duration);
    final editors = switch (playlist.editLicense) {
      EditLicense.everyone => 'Anyone who can see it can edit',
      EditLicense.invitedOnly => 'Only invited people can edit',
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox.square(dimension: 120, child: PlaylistCover(url: playlist.coverUrl)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(playlist.name, style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text('${playlist.visibility.label} · $editors', style: muted),
                const SizedBox(height: 4),
                Text(
                  songs.isEmpty
                      ? plural(0, 'song')
                      : '${plural(songs.length, 'song')} · ${formatListeningTime(length)}',
                  style: muted,
                ),
                if (!canEdit) ...[
                  const SizedBox(height: 8),
                  Text('You can view this playlist but not edit it.', style: muted),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One song: cover, title, artist and length, and for an editor the handle
/// that drags it.
class _SongTile extends StatelessWidget {
  final PlaylistEntry entry;
  final int index;
  final bool canEdit;

  const _SongTile({required this.entry, required this.index, required this.canEdit});

  @override
  Widget build(BuildContext context) {
    final track = entry.track;
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox.square(
          dimension: 48,
          child: PlaylistCover(url: track.coverUrl, iconSize: 24),
        ),
      ),
      title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${track.artist} · ${_clock(track.duration)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: canEdit
          ? ReorderableDragStartListener(
              index: index,
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.drag_handle, semanticLabel: 'Move'),
              ),
            )
          : null,
    );
  }
}

/// What shows under a row being swiped away.
class _RemoveBackground extends StatelessWidget {
  const _RemoveBackground();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.error,
      child: Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.only(right: 24),
          child: Icon(Icons.delete_outline, color: scheme.onError),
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
          const Text("Couldn't load this playlist."),
          const SizedBox(height: 8),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

/// m:ss.
String _clock(Duration d) {
  final seconds = d.inSeconds;
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}
