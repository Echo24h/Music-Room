// GENERATED CODE - DO NOT MODIFY BY HAND

import 'package:hydration/hydration.dart';
import 'package:app/core/database/database.dart';
import 'package:app/aggregates/event/presentation/pages/event_recap_page.dart';
import 'package:app/aggregates/event/presentation/pages/events_page.dart';
import 'package:app/aggregates/event/presentation/pages/live_event_page.dart';
import 'package:app/aggregates/event/presentation/pages/upcoming_event_page.dart';
import 'package:app/aggregates/playlist/presentation/pages/playlist_detail_page.dart';
import 'package:app/aggregates/playlist/presentation/pages/playlists_page.dart';
import 'package:app/aggregates/user/presentation/pages/profile_page.dart';
import 'package:app/aggregates/user/presentation/pages/user_page.dart';
import 'package:app/shell/home_page.dart';

/// Generated screen hydration registry for immediate route mounting.
class AppScreenHydrationRegistry implements ScreenHydrationRegistry {
  @override
  final Map<Type, Set<DatabaseField>> routeImmediateFields = {
    PlaylistsPage: {
    },
    PlaylistDetailPage: {
      PlaylistViewField.title,
      PlaylistViewField.visibility,
      PlaylistViewField.editLicense,
      TrackViewField.title,
      TrackViewField.artist,
    },
    UserPage: {
      UserViewField.firstName,
      UserViewField.lastName,
      UserViewField.bio,
    },
    ProfilePage: {
      UserViewField.firstName,
      UserViewField.lastName,
      UserViewField.bio,
    },
    EventsPage: {
    },
    UpcomingEventPage: {
      EventViewField.status,
      EventViewField.currentTrackId,
      EventViewField.positionMs,
    },
    EventRecapPage: {
      EventViewField.status,
      EventViewField.currentTrackId,
      EventViewField.positionMs,
    },
    LiveEventPage: {
      EventViewField.status,
      EventViewField.currentTrackId,
      EventViewField.positionMs,
      EventViewField.voteLicense,
      QueueEntryViewField.voteCount,
    },
    HomePage: {
    },
  };
}
