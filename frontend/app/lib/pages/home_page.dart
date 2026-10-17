import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/features/event/data/event_source.dart';
import 'package:app/features/home/presentation/stores/home_store.dart';
import 'package:app/features/home/presentation/widgets/event_carousel.dart';
import 'package:app/features/home/presentation/widgets/friends_bar.dart';
import 'package:app/features/home/presentation/widgets/home_section.dart';
import 'package:app/features/home/presentation/widgets/recent_playlists.dart';
import 'package:app/features/music/playlist/data/playlist_source.dart';
import 'package:app/features/user/data/user_source.dart';
import 'package:app/globals/app_router.dart';
import 'package:app/pages/main_app_bar.dart';
import 'package:app/pages/main_shell.dart';

/// The first tab, where the app lands at launch and after signing in: the
/// user's events, friends and recent playlists. Pull down to refresh.
class HomePage extends StatefulWidget {
  /// Where "now" is for the events carousel. A parameter for tests.
  final DateTime Function() now;

  const HomePage({super.key, this.now = DateTime.now});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final HomeStore _store;

  @override
  void initState() {
    super.initState();
    // The router only lets a signed-in user reach the tabs.
    final user = (context.read<SessionStore>().state.value as SignedIn).user;
    _store = HomeStore(
      context.read<EventApi>(),
      context.read<UserApi>(),
      context.read<PlaylistApi>(),
      user.publicId,
      now: widget.now,
    )..start();
    // Kept alive by the tabs: back on Home, what changed elsewhere (an event
    // created, a playlist shared) shows. Null in tests without the shell.
    _shownTab = context.read<ShownTab?>()?.index?..addListener(_onTabShown);
  }

  ValueListenable<int>? _shownTab;

  void _onTabShown() {
    if (_shownTab?.value == 0) {
      _store.reload();
    }
  }

  @override
  void dispose() {
    _shownTab?.removeListener(_onTabShown);
    _store.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(),
      body: RefreshIndicator(
        onRefresh: _store.reload,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            HomeSection(
              title: 'Your events',
              onSeeAll: () => context.go(eventsRoute),
              child: ValueListenableBuilder(
                valueListenable: _store.events,
                builder: (context, state, _) {
                  const height = EventCarousel.height;
                  final timeline = state.data;
                  if (timeline != null &&
                      timeline.current.isEmpty &&
                      timeline.upcoming.isEmpty) {
                    return const SectionPlaceholder.message(
                      'No events yet. Find one in Events, or create your own.',
                      height: height,
                    );
                  }
                  if (timeline != null) {
                    return EventCarousel(
                      timeline: timeline,
                      now: widget.now,
                      onReturn: _store.reloadEvents,
                    );
                  }
                  if (state.error case final error?) {
                    return SectionPlaceholder.error(error,
                        height: height, onRetry: _store.reloadEvents);
                  }
                  return const SectionPlaceholder.loading(height: height);
                },
              ),
            ),
            HomeSection(
              title: 'Friends',
              child: ValueListenableBuilder(
                valueListenable: _store.friends,
                builder: (context, state, _) {
                  const height = FriendsBar.height;
                  final friends = state.data;
                  if (friends != null) {
                    return FriendsBar(friends: friends, onReturn: _store.reloadFriends);
                  }
                  if (state.error case final error?) {
                    return SectionPlaceholder.error(error,
                        height: height, onRetry: _store.reloadFriends);
                  }
                  return const SectionPlaceholder.loading(height: height);
                },
              ),
            ),
            HomeSection(
              title: 'Your playlists',
              onSeeAll: () => context.go(playlistsRoute),
              child: ValueListenableBuilder(
                valueListenable: _store.playlists,
                builder: (context, state, _) {
                  const height = RecentPlaylists.height;
                  final playlists = state.data;
                  if (playlists != null && playlists.isNotEmpty) {
                    return RecentPlaylists(playlists: playlists);
                  }
                  if (playlists != null) {
                    return const SectionPlaceholder.message(
                      'Create a playlist in the Playlists tab.',
                      height: 80,
                    );
                  }
                  if (state.error case final error?) {
                    return SectionPlaceholder.error(error,
                        height: height, onRetry: _store.reloadPlaylists);
                  }
                  return const SectionPlaceholder.loading(height: height);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
