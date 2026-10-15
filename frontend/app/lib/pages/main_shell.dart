import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:app/features/music/player/song_player_sheet.dart';

/// The signed-in layout: the current tab, with the bottom bar to switch tabs
/// and, above it, the song playing ([MiniPlayerBar]).
///
/// [navigationShell] is go_router's StatefulShellRoute (globals/app_router.dart):
/// it holds one navigation stack per tab, so a tab keeps its state and its
/// pushed pages while another is shown. The destinations below are in the
/// same order as its branches.
class MainShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayerBar(),
          NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            // A tab always opens on its first page, at its plain address: the
            // Playlists tab on All rather than on the last pill picked (the pill
            // is part of the address, see PlaylistsPage). What a page has loaded
            // is kept either way, since the shell keeps each tab's page alive.
            onDestinationSelected: (index) =>
                navigationShell.goBranch(index, initialLocation: true),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.queue_music_outlined),
                selectedIcon: Icon(Icons.queue_music),
                label: 'Playlists',
              ),
              NavigationDestination(
                icon: Icon(Icons.event_outlined),
                selectedIcon: Icon(Icons.event),
                label: 'Events',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
