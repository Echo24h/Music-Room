import 'dart:async';
import 'package:flutter/foundation.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/user/relationship.dart';
import 'package:app/core/models/user/user_profile.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/aggregates/user/domain/user_editor.dart';

/// Someone's profile page: their profile as the viewer may see it, and where
/// the viewer stands with them.
///
/// Driven by [UserEditor] via Chihuahua command context.
class UserPageStore {
  final UserEditor editor;
  final String targetPublicId;

  final ValueNotifier<ItemState<UserProfile>> profile = ValueNotifier(ItemState.initial());
  final ValueNotifier<ItemState<Relationship>> relationship = ValueNotifier(ItemState.initial());

  bool _stopped = false;

  UserPageStore(this.editor, this.targetPublicId);

  Future<void> start() => refresh();

  Future<void> refresh() async {
    await Future.wait([_loadProfile(), _loadRelationship()]);
  }

  void stop() {
    _stopped = true;
    profile.dispose();
    relationship.dispose();
  }

  Future<void> addFriend() => _act(() => editor.sendFriendRequest(targetPublicId));

  Future<void> acceptRequest() =>
      _act(() => editor.acceptFriendRequest(_incomingRequestId()));

  Future<void> declineRequest() =>
      _act(() => editor.declineFriendRequest(_incomingRequestId()));

  Future<void> removeFriend() => _act(() => editor.removeFriend(targetPublicId));

  Future<void> block() => _act(() => editor.block(targetPublicId));

  Future<void> unblock() => _act(() => editor.unblock(targetPublicId));

  int _incomingRequestId() => relationship.value.data!.incomingRequestId!;

  Future<void> _act(Future<void> Function() call) async {
    await call();
    await refresh();
  }

  Future<void> _loadProfile() async {
    _set(profile, ItemState.loading(profile.value.data));
    try {
      _set(profile, ItemState.success(await editor.getProfile(targetPublicId)));
    } on AppError catch (error) {
      _set(profile, ItemState<UserProfile>.error(error, null));
    }
  }

  Future<void> _loadRelationship() async {
    _set(relationship, ItemState.loading(relationship.value.data));
    try {
      _set(
        relationship,
        ItemState.success(await editor.relationship(targetPublicId)),
      );
    } on AppError catch (error) {
      _set(relationship, ItemState.error(error, relationship.value.data));
    }
  }

  void _set<T>(ValueNotifier<T> notifier, T value) {
    if (!_stopped) {
      notifier.value = value;
    }
  }
}
