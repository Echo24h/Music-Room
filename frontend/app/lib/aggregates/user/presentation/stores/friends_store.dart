import 'dart:async';
import 'package:flutter/foundation.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/user/friend_request.dart';
import 'package:app/core/models/user/friend_summary.dart';
import 'package:app/core/models/user/user_summary.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/aggregates/user/domain/user_editor.dart';

/// The friends page store: searching people, and the viewer's requests, friends and blocks.
/// Driven by [UserEditor] through Chihuahua command context.
class FriendsStore {
  final UserEditor editor;

  static const searchDelay = Duration(milliseconds: 300);
  static const searchLimit = 20;

  final ValueNotifier<ListState<FriendSummary>> friends = ValueNotifier(ListState.initial());
  final ValueNotifier<ListState<FriendRequest>> incoming = ValueNotifier(ListState.initial());
  final ValueNotifier<ListState<FriendRequest>> outgoing = ValueNotifier(ListState.initial());
  final ValueNotifier<ListState<UserSummary>> blocked = ValueNotifier(ListState.initial());
  final ValueNotifier<ListState<UserSummary>> results = ValueNotifier(ListState.initial());

  String get query => _query;
  String _query = '';

  String get resultsQuery => _resultsQuery;
  String _resultsQuery = '';

  int _generation = 0;
  Timer? _searchTimer;
  bool _stopped = false;

  FriendsStore(this.editor);

  Future<void> start() => refresh();

  Future<void> refresh() async {
    await Future.wait([
      _loadFriends(),
      _loadRequests(incoming: true),
      _loadRequests(incoming: false),
      _loadBlocked(),
    ]);
  }

  void stop() {
    _stopped = true;
    _searchTimer?.cancel();
    friends.dispose();
    incoming.dispose();
    outgoing.dispose();
    blocked.dispose();
    results.dispose();
  }

  void setQuery(String raw) {
    final next = raw.trim();
    if (next == _query) return;
    _query = next;
    _searchTimer?.cancel();
    if (next.isEmpty) {
      _generation++;
      _resultsQuery = '';
      _set(results, ListState.initial());
      return;
    }
    _searchTimer = Timer(searchDelay, () => _search(next));
  }

  void search(String text) => setQuery(text);

  Future<void> reloadResults() => _search(_query);
  Future<void> reloadIncoming() => _loadRequests(incoming: true);
  Future<void> reloadOutgoing() => _loadRequests(incoming: false);
  Future<void> reloadBlocked() => _loadBlocked();
  Future<void> reloadFriends() => _loadFriends();

  Future<void> accept(FriendRequest request) => _act(
        () => editor.acceptFriendRequest(request.id),
        () => Future.wait([_loadFriends(), _loadRequests(incoming: true)]),
      );

  Future<void> decline(FriendRequest request) => _act(
        () => editor.declineFriendRequest(request.id),
        () => _loadRequests(incoming: true),
      );

  Future<void> cancel(FriendRequest request) => _act(
        () => editor.declineFriendRequest(request.id),
        () => _loadRequests(incoming: false),
      );

  Future<void> removeFriend(FriendSummary friend) => _act(
        () => editor.removeFriend(friend.publicId),
        _loadFriends,
      );

  Future<void> unblock(UserSummary user) => _act(
        () => editor.unblock(user.publicId),
        _loadBlocked,
      );

  Future<void> _act(Future<void> Function() call, Future<void> Function() reload) async {
    await call();
    await reload();
  }

  Future<void> _search(String text) async {
    final generation = ++_generation;
    _set(results, ListState.loading(results.value.data));
    try {
      final found = await editor.searchUsers(text, limit: searchLimit);
      if (!_stopped && generation == _generation) {
        _resultsQuery = text;
        _set(results, ListState.success(found));
      }
    } on AppError catch (error) {
      if (!_stopped && generation == _generation) {
        _resultsQuery = text;
        _set(results, ListState.error(error, results.value.data));
      }
    }
  }

  Future<void> _loadFriends() => _loadList(friends, () => editor.getFriends());

  Future<void> _loadRequests({required bool incoming}) => _loadList(
        incoming ? this.incoming : outgoing,
        () => editor.getFriendRequests(incoming: incoming),
      );

  Future<void> _loadBlocked() => _loadList(blocked, () => editor.getBlockedUsers());

  Future<void> _loadList<T>(ValueNotifier<ListState<T>> notifier, Future<List<T>> Function() fetch) async {
    _set(notifier, ListState.loading(notifier.value.data));
    try {
      _set(notifier, ListState.success(await fetch()));
    } on AppError catch (error) {
      _set(notifier, ListState.error(error, notifier.value.data));
    }
  }

  void _set<T>(ValueNotifier<T> notifier, T value) {
    if (!_stopped) {
      notifier.value = value;
    }
  }
}
