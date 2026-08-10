import 'dart:async';

import 'package:app/core/controllers/repository_controller.dart';
import 'package:app/core/controllers/search_controller.dart';
import 'package:app/core/controllers/selection_controllers.dart';
import 'package:app/core/models/models.dart';
import 'package:app/core/search/search.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/features/music/song/data/song_repository.dart';
import 'package:flutter/material.dart';

class PlaylistPageStore {
  /// 1. REPOSITORY CONTROLLER
  late final RepositoryController<SongRepository> _songController;

  /// 2. SELECTION CONTROLLER
  /// Holds the selected or active song ID within this playlist.
  late final SelectionController<String, Song> selection =
      SelectionController<String, Song>(initialID: null);

  /// 3. SEARCH CONTROLLER
  /// Filters the loaded songs by title or artist.
  late final TextSearchController<Song> search;

  /// Reactive state for Playlist Header details (Title, Cover Art, Track Count).
  final ValueNotifier<ItemState<Playlist>> playlists = ValueNotifier(ItemState.initial());

  /// Reactive state for the list of songs in the playlist.
  final ValueNotifier<ListState<Song>> songs = ValueNotifier(ListState.initial());

  PlaylistPageStore({
    required SongRepository songRepo,
  })  : _songController = RepositoryController(repository: songRepo),
        search = TextSearchController(
            fallback: All<Song>(),
            queryBuilder: (text) {
              return ((Song s) => s.title)
                  .contains(text, caseSensitive: false)
                  .or(((Song s) => s.artist).contains(text, caseSensitive: false))
                  .orDefaultWhenEmpty(All<Song>(), text);
            });

  // =============================================================================
  // COMPUTED GETTERS
  // =============================================================================

  /// Computes the filtered list of songs based on search query predicate.
  List<Song> get filteredSongs {
    final rawSongs = songs.value.data ?? <Song>[];
    return search.filter(rawSongs);
  }

  /// Resolves and returns the currently selected [Song] instance, or `null` if none is selected.
  Song? get selectedSong {
    return selection.resolveSelectedItem(songs.value.data, (song) => song.id);
  }

  /// Fetches mock songs and updates the reactive [songs] state.
  Future<List<Song>> getMockSongs() async {
    songs.value = ListState.loading(songs.value.data);

    // Simulate network latency (500ms)
    await Future.delayed(const Duration(milliseconds: 500));

    final mockData = [
      Song(
        id: 's1',
        title: 'Midnight City Dreams',
        artist: 'Solaris & The Echoes',
        duration: '3:45',
        albumArtUrl: 'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=200',
        isLiked: true,
      ),
      Song(
        id: 's2',
        title: 'Sunset Coast Highway',
        artist: 'Aura Waves',
        duration: '4:12',
        albumArtUrl: 'https://images.unsplash.com/photo-1518609878373-06d740f60d8b?w=200',
        isLiked: false,
      ),
      Song(
        id: 's3',
        title: 'Neon Horizon',
        artist: 'Cyber Pulse',
        duration: '3:20',
        albumArtUrl: 'https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=200',
        isLiked: true,
      ),
      Song(
        id: 's4',
        title: 'Coffee & Raindrops',
        artist: 'Lo-Fi Chill Collective',
        duration: '2:55',
        albumArtUrl: 'https://images.unsplash.com/photo-1508700115892-45ecd05ae2ad?w=200',
        isLiked: false,
      ),
      Song(
        id: 's5',
        title: 'Starlight Acoustic',
        artist: 'Luna Grove',
        duration: '3:50',
        albumArtUrl: 'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=200',
        isLiked: true,
      ),
      Song(
        id: 's6',
        title: 'Summer Breeze Symphony',
        artist: 'Ocean Groove',
        duration: '4:05',
        albumArtUrl: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=200',
        isLiked: false,
      ),
      Song(
        id: 's7',
        title: 'Velvet Sky Lounge',
        artist: 'Midnight Jazz Trio',
        duration: '5:10',
        albumArtUrl: 'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=200',
        isLiked: false,
      ),
    ];

    songs.value = ListState.success(mockData);
    return mockData;
  }

  /// Initializes the store and starts listening to the song stream.
  ///
  /// Call this when the feature is mounted or navigated to.
  Future<void> start() async {
    await getMockSongs();
  }

  void stop() {
    _songController.dispose();
    selection.dispose();
    search.dispose();
    playlists.dispose();
    songs.dispose();
  }
}