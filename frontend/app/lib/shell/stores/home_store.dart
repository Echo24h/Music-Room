import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:chihuahua/chihuahua.dart';

import 'package:app/core/database/database.dart' hide Playlist, Event, User;
import 'package:app/core/errors/app_error.dart';
import 'package:app/core/errors/error_mapper.dart';
import 'package:app/core/mapping/event.mapping.dart';
import 'package:app/core/mapping/playlist.mapping.dart';
import 'package:app/core/mapping/user.mapping.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/models/playlist/playlist_summary.dart';
import 'package:app/core/models/user/friend_summary.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/gen/chihuahua/v1/chihuahua.event.dart' as app_events;
import 'package:app/gen/music_room/v1/services/event_service.pb.dart' as $event_pb;
import 'package:app/gen/music_room/v1/services/playlist_service.pb.dart' as $playlist_pb;
import 'package:app/gen/music_room/v1/services/user_service.pb.dart' as $user_pb;

/// The Home tab's three sections: the signed-in user's events, friends, and recent playlists.
///
/// Driven by reactive database watch streams when local DB is available,
/// removing redundant unary summary network requests for offline resilience.
class HomeStore {
  final ChihuahuaClient client;
  final String _userPublicId;
  final DateTime Function() _now;
  final AppDatabase? db;

  static const playlistCount = 5;

  final ValueNotifier<ItemState<EventTimeline>> events = ValueNotifier(ItemState.initial());
  final ValueNotifier<ListState<FriendSummary>> friends = ValueNotifier(ListState.initial());
  final ValueNotifier<ListState<PlaylistSummary>> playlists = ValueNotifier(ListState.initial());

  StreamSubscription? _playlistsSub;
  StreamSubscription? _eventsSub;
  bool _stopped = false;

  HomeStore(
    this.client,
    this._userPublicId, {
    this.db,
    DateTime Function() now = DateTime.now,
  }) : _now = now;

  Future<void> start() async {
    if (db != null) {
      _initWatchStreams();
    }
    await reload();
  }

  void _initWatchStreams() {
    _playlistsSub = (db!.select(db!.playlists)..where((tbl) => tbl.isDeleted.equals(false)))
        .watch()
        .listen((rows) {
      final found = [
        for (final p in rows.take(playlistCount))
          PlaylistSummary(
            publicId: p.aggregateId,
            name: p.title,
            songCount: 0,
          )
      ];
      _set(playlists, ListState.success(found, hasReachedEnd: true));
    });

    _eventsSub = (db!.select(db!.events)..where((tbl) => tbl.isDeleted.equals(false)))
        .watch()
        .listen((rows) {
      final found = [
        for (final e in rows)
          EventSummary(
            publicId: e.aggregateId,
            name: e.aggregateId.length > 8 ? 'Event ${e.aggregateId.substring(0, 8)}' : e.aggregateId,
            status: e.status.name,
            createdAt: DateTime.now(),
            voteLicense: e.voteLicense,
          )
      ];
      _set(events, ItemState.success(EventTimeline.from(found, _now())));
    });
  }

  void stop() {
    _stopped = true;
    _playlistsSub?.cancel();
    _eventsSub?.cancel();
    events.dispose();
    friends.dispose();
    playlists.dispose();
  }

  Future<void> reload() async {
    await Future.wait([reloadEvents(), reloadFriends(), reloadPlaylists()]);
  }

  Future<void> reloadEvents() async {
    if (db != null) {
      // Replaced by watch stream on the local database
      return;
    }
    _set(events, ItemState.loading(events.value.data));
    try {
      final req = $event_pb.GetMusicEventsRequest(userPublicId: _userPublicId);
      final (response, _) = await client.commandContext.call<$event_pb.GetMusicEventsRequest, $event_pb.GetMusicEventsResponse>(
        event: app_events.EventRegistry.eventService_getMusicEvents,
        request: req,
      );
      final found = [for (final e in response.events) e.toSummary()];
      _set(events, ItemState.success(EventTimeline.from(found, _now())));
    } catch (e, st) {
      _set(events, ItemState.error(ErrorMapper.from(e, st), events.value.data));
    }
  }

  Future<void> reloadFriends() => _loadList(friends, () async {
        final req = $user_pb.GetFriendsRequest(userPublicId: _userPublicId);
        final (response, _) = await client.commandContext.call<$user_pb.GetFriendsRequest, $user_pb.GetFriendsResponse>(
          event: app_events.EventRegistry.userService_getFriends,
          request: req,
        );
        return [for (final f in response.friends) f.toFriendSummary()];
      });

  Future<void> reloadPlaylists() async {
    if (db != null) {
      // Replaced by watch stream on the local database
      return;
    }
    return _loadList(playlists, () async {
      final req = $playlist_pb.ListPlaylistsRequest(viewerPublicId: _userPublicId);
      final (response, _) = await client.commandContext.call<$playlist_pb.ListPlaylistsRequest, $playlist_pb.ListPlaylistsResponse>(
        event: app_events.EventRegistry.playlistService_listPlaylists,
        request: req,
      );
      return [for (final p in response.playlists.take(playlistCount)) p.toSummary()];
    });
  }

  Future<void> _loadList<T>(
    ValueNotifier<ListState<T>> state,
    Future<List<T>> Function() fetch,
  ) async {
    _set(state, ListState.loading(state.value.data));
    try {
      _set(state, ListState.success(await fetch(), hasReachedEnd: true));
    } on AppError catch (error) {
      _set(state, ListState.error(error, state.value.data));
    } catch (e) {
      _set(state, ListState.error(UnknownError(e.toString()), state.value.data));
    }
  }

  void _set<S>(ValueNotifier<S> state, S next) {
    if (!_stopped) {
      state.value = next;
    }
  }
}
