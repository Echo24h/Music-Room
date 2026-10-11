import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:chihuahua/chihuahua.dart';

import 'package:app/core/database/database.dart' hide Playlist, Event, User;
import 'package:app/services/auth/stores/session_store.dart';
import 'package:app/shell/stores/home_store.dart';
import 'package:app/shell/widgets/event_carousel.dart';
import 'package:app/shell/widgets/friends_bar.dart';
import 'package:app/shell/widgets/home_section.dart';
import 'package:app/shell/widgets/recent_playlists.dart';
import 'package:app/shell/main_app_bar.dart';
import 'package:hydration/hydration.dart';

/// The first tab, where the app lands at launch and after signing in: the
/// user's events, friends and recent playlists. Pull down to refresh.
@HydratedRoute()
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
    AppDatabase? db;
    try {
      db = context.read<AppDatabase?>();
    } catch (_) {
      try {
        db = context.read<AppDatabase>();
      } catch (_) {}
    }
    _store = HomeStore(
      context.read<ChihuahuaClient>(),
      user.publicId,
      db: db,
      now: widget.now,
    )..start();
  }

  @override
  void dispose() {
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
              title: 'Events',
              child: ValueListenableBuilder(
                valueListenable: _store.events,
                builder: (context, state, _) {
                  const height = EventCarousel.height;
                  final timeline = state.data;
                  if (timeline != null) {
                    return EventCarousel(timeline: timeline, now: widget.now);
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
              title: 'Recent playlists',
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
                      'Playlists played at events will show up here.',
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
