// import 'package:app/pages/testPages/test_connection_page.dart';
import 'package:go_router/go_router.dart';

import 'package:app/pages/login_page.dart';
import 'package:app/pages/home_page.dart';
import 'package:app/pages/settings_page.dart';
import 'package:app/pages/playlist_page.dart';
import 'package:app/pages/permissions_page.dart';


// Note:
// Where to define stores
// Scenario A: The Store is Global (e.g., AuthStore, SettingsStore)
// If the Store holds data that the entire app needs to survive from launch to close, initialize it 
// above the Router (usually in main.dart alongside your AppNetwork).
//
// Scenario B: The Store is Page-Specific (e.g., PlaylistStore, SearchStore)
// If the Store is only used for one specific feature, initialize it at the Page/Route level.
// 
// If you initialize a PlaylistStore globally, it will stay in memory forever, and the next time 
// the user opens the playlist, they will see the old state! If you 
// initialize it at the page level, it gets properly garbage-collected when the user navigates away.

/// Central application navigation router powered by [GoRouter].
///
/// Handles route matching, initial location setup, and navigation payload parsing.
final GoRouter appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/home-page',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
    ),
    GoRoute(
      path: '/playlist',
      builder: (context, state) {
        final extraMap = state.extra as Map<String, String>?;
        return PlaylistPage(
          playlistName: extraMap?['name'],
          playlistImageUrl: extraMap?['imageUrl'],
        );
      },
    ),
    GoRoute(
      path: '/permissions',
      builder: (context, state) => const PermissionsPage(),
    ),

    //--------------------------- Test pages ---------------------------------------------------

    // GoRoute(
    //   path: '/test-connection-page',
    //   builder: (context, state) => const TestConnectionPage(),
    // ),
  ],
);