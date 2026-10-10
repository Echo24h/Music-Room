import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:chihuahua/chihuahua.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/mapping/event.mapping.dart';
import 'package:app/core/mapping/playlist.mapping.dart';
import 'package:app/core/mapping/user.mapping.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/models/playlist/playlist_summary.dart';
import 'package:app/core/models/user/friend_summary.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/gen/music_room/v1/services/event_service.pb.dart' as $event_pb;
import 'package:app/gen/music_room/v1/services/playlist_service.pb.dart' as $playlist_pb;
import 'package:app/gen/music_room/v1/services/user_service.pb.dart' as $user_pb;

/// The Home tab's three sections: the signed-in user's events, friends, and recent playlists.
///
/// Driven directly by Chihuahua command context without legacy Api sources.
class HomeStore {
  final ChihuahuaClient client;
  final String _userPublicId;
  final DateTime Function() _now;

  static const playlistCount = 5;

  final ValueNotifier<ItemState<EventTimeline>> events = ValueNotifier(ItemState.initial());
  final ValueNotifier<ListState<FriendSummary>> friends = ValueNotifier(ListState.initial());
  final ValueNotifier<ListState<PlaylistSummary>> playlists = ValueNotifier(ListState.initial());

  bool _stopped = false;

  HomeStore(
    this.client,
    this._userPublicId, {
    DateTime Function() now = DateTime.now,
  }) : _now = now;

  Future<void> start() => reload();

  void stop() {
    _stopped = true;
    events.dispose();
    friends.dispose();
    playlists.dispose();
  }

  Future<void> reload() async {
    await Future.wait([reloadEvents(), reloadFriends(), reloadPlaylists()]);
  }

  Future<void> reloadEvents() async {
    _set(events, ItemState.loading(events.value.data));
    try {
      final req = $event_pb.GetMusicEventsRequest(userPublicId: _userPublicId);
      final (response, _) = await client.commandContext.call<$event_pb.GetMusicEventsRequest, $event_pb.GetMusicEventsResponse>(
        event: 'EventService.GetMusicEvents',
        request: req,
      );
      final found = [for (final e in response.events) e.toSummary()];
      _set(events, ItemState.success(EventTimeline.from(found, _now())));
    } on AppError catch (error) {
      _set(events, ItemState.error(error, events.value.data));
    } catch (e) {
      _set(events, ItemState.error(UnknownError(e.toString()), events.value.data));
    }
  }

  Future<void> reloadFriends() => _loadList(friends, () async {
        final req = $user_pb.GetFriendsRequest(userPublicId: _userPublicId);
        final (response, _) = await client.commandContext.call<$user_pb.GetFriendsRequest, $user_pb.GetFriendsResponse>(
          event: 'UserService.GetFriends',
          request: req,
        );
        return [for (final f in response.friends) f.toFriendSummary()];
      });

  Future<void> reloadPlaylists() => _loadList(playlists, () async {
        final req = $playlist_pb.ListPlaylistsRequest(viewerPublicId: _userPublicId);
        final (response, _) = await client.commandContext.call<$playlist_pb.ListPlaylistsRequest, $playlist_pb.ListPlaylistsResponse>(
          event: 'PlaylistService.ListPlaylists',
          request: req,
        );
        return [for (final p in response.playlists.take(playlistCount)) p.toSummary()];
      });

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
