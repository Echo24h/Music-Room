import 'package:app/core/controllers/search_controller.dart';
import 'package:app/features/music/playlist/presentation/stores/playlist_page_store.dart';
import 'package:app/features/music/song/data/song_repository.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/widget_previews.dart';
import 'package:go_router/go_router.dart';
import 'package:app/globals/app_router.dart';

import 'package:app/core/models/models.dart';
import 'package:app/core/network/app_network.dart';
import 'package:app/core/search/search.dart';
import 'package:app/core/theme/app_dimens.dart';

class PlaylistPage extends StatefulWidget {
  final String? playlistName;
  final String? playlistImageUrl;

  // Store is NOT in the constructor!
  const PlaylistPage({super.key, this.playlistName, this.playlistImageUrl});

  @override
  State<PlaylistPage> createState() => _PlaylistPageState2();
}

// I extract the default fields for now.
Playlist defaultPlaylist = Playlist(
  id: 'p0',
  title: 'Default Playlist',
  imageUrl: 'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=400',
  trackCount: 34,
  isMyPlaylist: true,
  participantAvatars: const [
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
    'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200',
  ],
);

class _PlaylistPageState2 extends State<PlaylistPage> {
  late final TextSearchController<Song> _searchController;

  late String _title;
  late String _imageUrl;
  late final PlaylistPageStore store;

  @override
  void initState() {
    super.initState();
    // 1. Init the default fields
    _title = widget.playlistName ?? defaultPlaylist.title;
    _imageUrl = widget.playlistImageUrl ?? defaultPlaylist.imageUrl;

    // 2. Set up the search controller that provides a filter function
    _searchController = TextSearchController<Song>(
      fallback: All<Song>(),
      queryBuilder: (text) {
        return ((Song s) => s.title)
            .contains(text, caseSensitive: false)
            .or(((Song s) => s.artist).contains(text, caseSensitive: false))
            .orDefaultWhenEmpty(All<Song>(), text);
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // 1. Grab the network and create the store ONCE when dependencies resolve
    final appNetwork = context.read<AppNetwork>();
    final songRepo = SongRepository.create(appNetwork);
    store = PlaylistPageStore(songRepo: songRepo);

    // 2. Trigger loading songs safely here
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // we would need to change to watch
      store.getMockSongs();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleLike(String songId) {
    setState(() {
      store.songs.value.copyWith(
          data: store.songs.value.data?.map((song) {
        if (song.id == songId) {
          return Song(
            id: song.id,
            title: song.title,
            artist: song.artist,
            duration: song.duration,
            albumArtUrl: song.albumArtUrl,
            isLiked: !song.isLiked,
          );
        }
        return song;
      }).toList());
    });
  }

  void _removeSong(String songId, String songTitle) {
    setState(() {
      List<Song>? copy = store.songs.value.data;
      copy?.removeWhere((song) => song.id == songId);
      store.songs.value.copyWith(data: copy);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed "$songTitle" from playlist'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              // to do
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([
        store.songs,
        store.search.textController,
      ]),
      builder: (context, _) {
        // Evaluate filtered list inside the builder so updates trigger a recalculation
        final filtered = store.filteredSongs;

        return Scaffold(
          backgroundColor: colorScheme.surface,
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(homeRoute);
                }
              },
            ),
            title: const Text('Playlist Details'),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.more_vert_rounded),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Playlist options')),
                  );
                },
              ),
            ],
          ),
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppDimens.spacingL),
                  child: Column(
                    children: [
                      PlaylistHeader(
                        imageUrl: _imageUrl,
                        title: _title,
                        songCount: store.songs.value.data?.length ?? 0,
                      ),
                      const SizedBox(height: AppDimens.spacingL),
                      const PlaylistActionButtons(),
                      const SizedBox(height: AppDimens.spacingXL),
                      PlaylistSearchBar(
                        controller: store.search.textController,
                        searchQuery: store.search.textController.text,
                        onChanged: (value) {
                          // TextEditingController updates automatically on type;
                          // no need to set text or call setState manually.
                        },
                        onClear: () {
                          store.search.textController.clear();
                        },
                      ),
                      const SizedBox(height: AppDimens.spacingM),
                      PlaylistSectionHeader(count: filtered.length),
                    ],
                  ),
                ),
              ),
              filtered.isEmpty
                  ? const SliverToBoxAdapter(child: PlaylistEmptyState())
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.spacingL,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final song = filtered[index];
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppDimens.spacingS,
                              ),
                              child: SongCardTile(
                                song: song,
                                onToggleLike: () => _toggleLike(song.id),
                                onRemove: () => _removeSong(song.id, song.title),
                              ),
                            );
                          },
                          childCount: filtered.length,
                        ),
                      ),
                    ),
              const SliverToBoxAdapter(
                child: SizedBox(height: AppDimens.spacingXL),
              ),
            ],
          ),
        );
      },
    );
  }
}

class PlaylistHeader extends StatelessWidget {
  final String imageUrl;
  final String title;
  final int songCount;

  const PlaylistHeader({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.songCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppDimens.radiusXL),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.15),
                    blurRadius: AppDimens.spacingM,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppDimens.radiusXL),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: colorScheme.primaryContainer,
                    child: Icon(
                      Icons.queue_music_rounded,
                      size: AppDimens.iconXL,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -AppDimens.spacingXXS,
              right: -AppDimens.spacingXXS,
              child: Container(
                padding: const EdgeInsets.all(AppDimens.spacingXS),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colorScheme.surface,
                    width: 3,
                  ),
                ),
                child: Icon(
                  Icons.playlist_play_rounded,
                  size: AppDimens.iconM,
                  color: colorScheme.onPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.spacingM),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.queue_music_rounded,
              color: colorScheme.primary,
              size: AppDimens.iconM,
            ),
            const SizedBox(width: AppDimens.spacingXS),
            Flexible(
              child: Text(
                title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.spacingXS),
        Text(
          '$songCount songs • 24 min',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class PlaylistActionButtons extends StatelessWidget {
  const PlaylistActionButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: SizedBox(
            height: AppDimens.spacingXXL,
            child: FilledButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Playing playlist...')),
                );
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Play All'),
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radiusL),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppDimens.spacingS),
        Expanded(
          child: SizedBox(
            height: AppDimens.spacingXXL,
            child: OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Shuffling songs...')),
                );
              },
              icon: const Icon(Icons.shuffle_rounded),
              label: const Text('Shuffle'),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: colorScheme.outlineVariant,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radiusL),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class PlaylistSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String searchQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const PlaylistSearchBar({
    super.key,
    required this.controller,
    required this.searchQuery,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Search songs or artists in playlist...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear_rounded),
                onPressed: onClear,
              )
            : null,
      ),
    );
  }
}

class PlaylistSectionHeader extends StatelessWidget {
  final int count;

  const PlaylistSectionHeader({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Added Songs ($count)',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline_rounded),
          tooltip: 'Add Song',
          color: colorScheme.primary,
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Add songs feature opened')),
            );
          },
        ),
      ],
    );
  }
}

@Preview(name: 'Default Empty State')
Widget previewAppEmptyState() {
  return const MaterialApp(
    home: Scaffold(
      body: AppEmptyState(
        icon: Icons.search_off_rounded,
        title: 'No results found',
        message: 'Try adjusting your search filters.',
      ),
    ),
  );
}

class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.spacingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min, // Keeps it tightly packed
          children: [
            Icon(
              icon,
              size: AppDimens.iconXL, // e.g., 48
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppDimens.spacingM), // e.g., 16
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimens.spacingXS), // e.g., 8
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class PlaylistEmptyState extends StatelessWidget {
  const PlaylistEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.all(AppDimens.pagePadding(context)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: AppDimens.iconXL,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: AppDimens.spacingM),
          Text(
            'No songs found',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppDimens.spacingS),
          Text(
            'Try searching with a different song or artist name.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class SongCardTile extends StatelessWidget {
  final Song song;
  final VoidCallback onToggleLike;
  final VoidCallback onRemove;

  const SongCardTile({
    super.key,
    required this.song,
    required this.onToggleLike,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimens.spacingS,
          vertical: AppDimens.spacingXXS,
        ),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(AppDimens.radiusS),
          child: Image.network(
            song.albumArtUrl,
            width: AppDimens.spacingXXL,
            height: AppDimens.spacingXXL,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              width: AppDimens.spacingXXL,
              height: AppDimens.spacingXXL,
              color: colorScheme.surfaceContainerHighest,
              child: Icon(
                Icons.music_note_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        title: Text(
          song.title,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Row(
          children: [
            Expanded(
              child: Text(
                song.artist,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '• ${song.duration}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                song.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: song.isLiked ? Colors.red : colorScheme.onSurfaceVariant,
                size: AppDimens.iconM,
              ),
              onPressed: onToggleLike,
            ),
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert_rounded,
                color: colorScheme.onSurfaceVariant,
                size: AppDimens.iconM,
              ),
              onSelected: (action) {
                if (action == 'Remove') {
                  onRemove();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$action "${song.title}"')),
                  );
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'Play Next',
                  child: Row(
                    children: [
                      Icon(Icons.playlist_add_rounded, size: AppDimens.iconM),
                      SizedBox(width: AppDimens.spacingS),
                      Text('Play Next'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'Share',
                  child: Row(
                    children: [
                      Icon(Icons.share_outlined, size: AppDimens.iconM),
                      SizedBox(width: AppDimens.spacingS),
                      Text('Share Song'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'Remove',
                  child: Row(
                    children: [
                      Icon(
                        Icons.remove_circle_outline,
                        size: AppDimens.iconM,
                        color: colorScheme.error,
                      ),
                      SizedBox(width: AppDimens.spacingS),
                      Text(
                        'Remove from Playlist',
                        style: TextStyle(color: colorScheme.error),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Playing "${song.title}"')),
          );
        },
      ),
    );
  }
}



// We keep it for now
// class _PlaylistPageState extends State<PlaylistPage> {
//   final TextEditingController _searchController = TextEditingController();

//   String _searchQuery = '';

//   late String _title;

//   late String _imageUrl;

//   final List<Song> _initialSongs = [
//     Song(
//       id: 's1',
//       title: 'Midnight City Dreams',
//       artist: 'Solaris & The Echoes',
//       duration: '3:45',
//       albumArtUrl:
//           'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=200',
//       isLiked: true,
//     ),
//     Song(
//       id: 's2',
//       title: 'Sunset Coast Highway',
//       artist: 'Aura Waves',
//       duration: '4:12',
//       albumArtUrl:
//           'https://images.unsplash.com/photo-1518609878373-06d740f60d8b?w=200',
//       isLiked: false,
//     ),
//     Song(
//       id: 's3',
//       title: 'Neon Horizon',
//       artist: 'Cyber Pulse',
//       duration: '3:20',
//       albumArtUrl:
//           'https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=200',
//       isLiked: true,
//     ),
//     Song(
//       id: 's4',
//       title: 'Coffee & Raindrops',
//       artist: 'Lo-Fi Chill Collective',
//       duration: '2:55',
//       albumArtUrl:
//           'https://images.unsplash.com/photo-1508700115892-45ecd05ae2ad?w=200',
//       isLiked: false,
//     ),
//     Song(
//       id: 's5',
//       title: 'Starlight Acoustic',
//       artist: 'Luna Grove',
//       duration: '3:50',
//       albumArtUrl:
//           'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=200',
//       isLiked: true,
//     ),
//     Song(
//       id: 's6',
//       title: 'Summer Breeze Symphony',
//       artist: 'Ocean Groove',
//       duration: '4:05',
//       albumArtUrl:
//           'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=200',
//       isLiked: false,
//     ),
//     Song(
//       id: 's7',
//       title: 'Velvet Sky Lounge',
//       artist: 'Midnight Jazz Trio',
//       duration: '5:10',
//       albumArtUrl:
//           'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=200',
//       isLiked: false,
//     ),
//   ];

//   late List<Song> _songs;

//   List<Song> get _filteredSongs {
//     if (_searchQuery.trim().isEmpty) {
//       return _songs;
//     }
//     return _songs.where((song) {
//       final query = _searchQuery.toLowerCase();
//       return song.title.toLowerCase().contains(query) ||
//           song.artist.toLowerCase().contains(query);
//     }).toList();
//   }

//   Playlist defaultPlaylist = Playlist(
//       title: 'Chill Vibes 2026',
//       imageUrl:
//           'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=400');


//   late final MusicStore _musicStore;

//   @override
//   void initState() {
//     super.initState();

//     // Init the default playlist
//     _title = widget.playlistName ?? defaultPlaylist.title;
//     _imageUrl = widget.playlistImageUrl ?? defaultPlaylist.imageUrl;
//   }


//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
    
//     // 1. Grab the network and create the store ONCE when dependencies resolve
//     final appNetwork = context.read<AppNetwork>();
//     _musicStore = Store.from(appNetwork, GrpcMusicSource.from, MusicStore.new);

//     // 2. Trigger loading songs safely here
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _musicStore.loadSongs(GetSongsRequest());
//     });
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   void _toggleLike(String songId) {
//     setState(() {
//       _songs = _songs.map((song) {
//         if (song.id == songId) {
//           return Song(
//             id: song.id,
//             title: song.title,
//             artist: song.artist,
//             duration: song.duration,
//             albumArtUrl: song.albumArtUrl,
//             isLiked: !song.isLiked,
//           );
//         }
//         return song;
//       }).toList();
//     });
//   }

//   Future<List<Song>> getMockSongs() async {
//     // Simulate network latency (500ms)
//     await Future.delayed(const Duration(milliseconds: 500));

//     return [
//       Song(
//         id: 's1',
//         title: 'Midnight City Dreams',
//         artist: 'Solaris & The Echoes',
//         duration: '3:45',
//         albumArtUrl:
//             'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=200',
//         isLiked: true,
//       ),
//       Song(
//         id: 's2',
//         title: 'Sunset Coast Highway',
//         artist: 'Aura Waves',
//         duration: '4:12',
//         albumArtUrl:
//             'https://images.unsplash.com/photo-1518609878373-06d740f60d8b?w=200',
//         isLiked: false,
//       ),
//       Song(
//         id: 's3',
//         title: 'Neon Horizon',
//         artist: 'Cyber Pulse',
//         duration: '3:20',
//         albumArtUrl:
//             'https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=200',
//         isLiked: true,
//       ),
//       Song(
//         id: 's4',
//         title: 'Coffee & Raindrops',
//         artist: 'Lo-Fi Chill Collective',
//         duration: '2:55',
//         albumArtUrl:
//             'https://images.unsplash.com/photo-1508700115892-45ecd05ae2ad?w=200',
//         isLiked: false,
//       ),
//       Song(
//         id: 's5',
//         title: 'Starlight Acoustic',
//         artist: 'Luna Grove',
//         duration: '3:50',
//         albumArtUrl:
//             'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=200',
//         isLiked: true,
//       ),
//       Song(
//         id: 's6',
//         title: 'Summer Breeze Symphony',
//         artist: 'Ocean Groove',
//         duration: '4:05',
//         albumArtUrl:
//             'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=200',
//         isLiked: false,
//       ),
//       Song(
//         id: 's7',
//         title: 'Velvet Sky Lounge',
//         artist: 'Midnight Jazz Trio',
//         duration: '5:10',
//         albumArtUrl:
//             'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=200',
//         isLiked: false,
//       ),
//     ];
//   }

//   void _removeSong(String songId, String songTitle) {
//     setState(() {
//       _songs.removeWhere((song) => song.id == songId);
//     });
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('Removed "$songTitle" from playlist'),
//         action: SnackBarAction(
//           label: 'Undo',
//           onPressed: () {
//             setState(() {
//               _songs = List.from(_initialSongs);
//             });
//           },
//         ),
//       ),
//     );
//   }


//   @override
//   Widget build(BuildContext context) {

//     final theme = Theme.of(context);
//     final colorScheme = theme.colorScheme;
//     final textTheme = theme.textTheme;
//     final filtered = _filteredSongs;
//     return Scaffold(
//       backgroundColor: colorScheme.surface,
//       appBar: AppBar(
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_rounded),
//           onPressed: () {
//             if (context.canPop()) {
//               context.pop();
//             } else {
//               context.go(homeRoute);
//             }
//           },
//         ),
//         title: const Text('Playlist Details'),
//         centerTitle: true,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.more_vert_rounded),
//             onPressed: () {
//               ScaffoldMessenger.of(
//                 context,
//               ).showSnackBar(const SnackBar(content: Text('Playlist options')));
//             },
//           ),
//         ],
//       ),
//       body: CustomScrollView(
//         slivers: [
//           SliverToBoxAdapter(
//             child: Padding(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 children: [
//                   Stack(
//                     alignment: Alignment.center,
//                     children: [
//                       Container(
//                         width: 120,
//                         height: 120,
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(24),
//                           boxShadow: [
//                             BoxShadow(
//                               color: colorScheme.shadow.withValues(alpha: 0.15),
//                               blurRadius: 16,
//                               offset: const Offset(0, 6),
//                             ),
//                           ],
//                         ),
//                         child: ClipRRect(
//                           borderRadius: BorderRadius.circular(24),
//                           child: Image.network(
//                             _imageUrl,
//                             fit: BoxFit.cover,
//                             errorBuilder: (context, error, stackTrace) =>
//                                 Container(
//                               color: colorScheme.primaryContainer,
//                               child: Icon(
//                                 Icons.queue_music_rounded,
//                                 size: 56,
//                                 color: colorScheme.onPrimaryContainer,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                       Positioned(
//                         bottom: -4,
//                         right: -4,
//                         child: Container(
//                           padding: const EdgeInsets.all(8),
//                           decoration: BoxDecoration(
//                             color: colorScheme.primary,
//                             shape: BoxShape.circle,
//                             border: Border.all(
//                               color: colorScheme.surface,
//                               width: 3,
//                             ),
//                           ),
//                           child: Icon(
//                             Icons.playlist_play_rounded,
//                             size: 22,
//                             color: colorScheme.onPrimary,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 16),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(
//                         Icons.queue_music_rounded,
//                         color: colorScheme.primary,
//                         size: 26,
//                       ),
//                       const SizedBox(width: 8),
//                       Flexible(
//                         child: Text(
//                           _title,
//                           style: textTheme.headlineSmall?.copyWith(
//                             fontWeight: FontWeight.bold,
//                             color: colorScheme.onSurface,
//                           ),
//                           textAlign: TextAlign.center,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 6),
//                   Text(
//                     '${_songs.length} songs • 24 min',
//                     style: textTheme.bodyMedium?.copyWith(
//                       color: colorScheme.onSurfaceVariant,
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Expanded(
//                         child: SizedBox(
//                           height: 48,
//                           child: FilledButton.icon(
//                             onPressed: () {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 const SnackBar(
//                                   content: Text('Playing playlist...'),
//                                 ),
//                               );
//                             },
//                             icon: const Icon(Icons.play_arrow_rounded),
//                             label: const Text('Play All'),
//                             style: FilledButton.styleFrom(
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(16),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: SizedBox(
//                           height: 48,
//                           child: OutlinedButton.icon(
//                             onPressed: () {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 const SnackBar(
//                                   content: Text('Shuffling songs...'),
//                                 ),
//                               );
//                             },
//                             icon: const Icon(Icons.shuffle_rounded),
//                             label: const Text('Shuffle'),
//                             style: OutlinedButton.styleFrom(
//                               side: BorderSide(
//                                 color: colorScheme.outlineVariant,
//                               ),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(16),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 24),
//                   TextField(
//                     controller: _searchController,
//                     onChanged: (value) {
//                       setState(() {
//                         _searchQuery = value;
//                       });
//                     },
//                     decoration: InputDecoration(
//                       hintText: 'Search songs or artists in playlist...',
//                       prefixIcon: const Icon(Icons.search_rounded),
//                       suffixIcon: _searchQuery.isNotEmpty
//                           ? IconButton(
//                               icon: const Icon(Icons.clear_rounded),
//                               onPressed: () {
//                                 _searchController.clear();
//                                 setState(() {
//                                   _searchQuery = '';
//                                 });
//                               },
//                             )
//                           : null,
//                       filled: true,
//                       fillColor: colorScheme.surfaceContainerLow,
//                       contentPadding: const EdgeInsets.symmetric(
//                         horizontal: 16,
//                         vertical: 14,
//                       ),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(16),
//                         borderSide: BorderSide.none,
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(16),
//                         borderSide: BorderSide(
//                           color: colorScheme.outlineVariant.withValues(
//                             alpha: 0.3,
//                           ),
//                         ),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(16),
//                         borderSide: BorderSide(
//                           color: colorScheme.primary,
//                           width: 2,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         'Added Songs (${filtered.length})',
//                         style: textTheme.titleMedium?.copyWith(
//                           fontWeight: FontWeight.bold,
//                           color: colorScheme.onSurface,
//                         ),
//                       ),
//                       IconButton(
//                         icon: const Icon(Icons.add_circle_outline_rounded),
//                         tooltip: 'Add Song',
//                         color: colorScheme.primary,
//                         onPressed: () {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(
//                               content: Text('Add songs feature opened'),
//                             ),
//                           );
//                         },
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           filtered.isEmpty
//               ? SliverToBoxAdapter(
//                   child: Padding(
//                     padding: const EdgeInsets.all(32),
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(
//                           Icons.search_off_rounded,
//                           size: 48,
//                           color: colorScheme.onSurfaceVariant,
//                         ),
//                         const SizedBox(height: 12),
//                         Text(
//                           'No songs found',
//                           style: textTheme.titleMedium?.copyWith(
//                             color: colorScheme.onSurface,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           'Try searching with a different song or artist name.',
//                           style: textTheme.bodyMedium?.copyWith(
//                             color: colorScheme.onSurfaceVariant,
//                           ),
//                           textAlign: TextAlign.center,
//                         ),
//                       ],
//                     ),
//                   ),
//                 )
//               : SliverPadding(
//                   padding: const EdgeInsets.symmetric(horizontal: 20),
//                   sliver: SliverList(
//                     delegate: SliverChildBuilderDelegate((context, index) {
//                       final song = filtered[index];
//                       return Padding(
//                         padding: const EdgeInsets.only(bottom: 12),
//                         child: Card(
//                           elevation: 0,
//                           color: colorScheme.surfaceContainerLow,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(16),
//                             side: BorderSide(
//                               color: colorScheme.outlineVariant.withValues(
//                                 alpha: 0.3,
//                               ),
//                             ),
//                           ),
//                           child: ListTile(
//                             contentPadding: const EdgeInsets.symmetric(
//                               horizontal: 12,
//                               vertical: 4,
//                             ),
//                             leading: ClipRRect(
//                               borderRadius: BorderRadius.circular(10),
//                               child: Image.network(
//                                 song.albumArtUrl,
//                                 width: 48,
//                                 height: 48,
//                                 fit: BoxFit.cover,
//                                 errorBuilder: (context, error, stackTrace) =>
//                                     Container(
//                                   width: 48,
//                                   height: 48,
//                                   color: colorScheme.surfaceContainerHighest,
//                                   child: Icon(
//                                     Icons.music_note_rounded,
//                                     color: colorScheme.onSurfaceVariant,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                             title: Text(
//                               song.title,
//                               style: textTheme.titleMedium?.copyWith(
//                                 fontWeight: FontWeight.bold,
//                                 color: colorScheme.onSurface,
//                               ),
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                             subtitle: Row(
//                               children: [
//                                 Expanded(
//                                   child: Text(
//                                     song.artist,
//                                     style: textTheme.bodySmall?.copyWith(
//                                       color: colorScheme.onSurfaceVariant,
//                                     ),
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                   ),
//                                 ),
//                                 Text(
//                                   '• ${song.duration}',
//                                   style: textTheme.bodySmall?.copyWith(
//                                     color: colorScheme.onSurfaceVariant,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             trailing: Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 IconButton(
//                                   icon: Icon(
//                                     song.isLiked
//                                         ? Icons.favorite_rounded
//                                         : Icons.favorite_border_rounded,
//                                     color: song.isLiked
//                                         ? Colors.red
//                                         : colorScheme.onSurfaceVariant,
//                                     size: 22,
//                                   ),
//                                   onPressed: () => _toggleLike(song.id),
//                                 ),
//                                 PopupMenuButton<String>(
//                                   icon: Icon(
//                                     Icons.more_vert_rounded,
//                                     color: colorScheme.onSurfaceVariant,
//                                     size: 22,
//                                   ),
//                                   onSelected: (action) {
//                                     if (action == 'Remove') {
//                                       _removeSong(song.id, song.title);
//                                     } else {
//                                       ScaffoldMessenger.of(
//                                         context,
//                                       ).showSnackBar(
//                                         SnackBar(
//                                           content: Text(
//                                             '$action "${song.title}"',
//                                           ),
//                                         ),
//                                       );
//                                     }
//                                   },
//                                   itemBuilder: (context) => [
//                                     const PopupMenuItem(
//                                       value: 'Play Next',
//                                       child: Row(
//                                         children: [
//                                           Icon(
//                                             Icons.playlist_add_rounded,
//                                             size: 20,
//                                           ),
//                                           SizedBox(width: 12),
//                                           Text('Play Next'),
//                                         ],
//                                       ),
//                                     ),
//                                     const PopupMenuItem(
//                                       value: 'Share',
//                                       child: Row(
//                                         children: [
//                                           Icon(Icons.share_outlined, size: 20),
//                                           SizedBox(width: 12),
//                                           Text('Share Song'),
//                                         ],
//                                       ),
//                                     ),
//                                     const PopupMenuItem(
//                                       value: 'Remove',
//                                       child: Row(
//                                         children: [
//                                           Icon(
//                                             Icons.remove_circle_outline,
//                                             size: 20,
//                                             color: Colors.red,
//                                           ),
//                                           SizedBox(width: 12),
//                                           Text(
//                                             'Remove from Playlist',
//                                             style: TextStyle(color: Colors.red),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                             onTap: () {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 SnackBar(
//                                   content: Text('Playing "${song.title}"'),
//                                 ),
//                               );
//                             },
//                           ),
//                         ),
//                       );
//                     }, childCount: filtered.length),
//                   ),
//                 ),
//           const SliverToBoxAdapter(child: SizedBox(height: 24)),
//         ],
//       ),
//     );
//   }
// }
