import 'dart:async';
import 'package:flutter/foundation.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/user/profile_update.dart';
import 'package:app/core/models/user/user_profile.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/aggregates/user/domain/user.dart';
import 'package:app/aggregates/user/presentation/widgets/avatar_image.dart';

/// The signed-in user's own profile store.
///
/// Stream-driven, listening directly to [UserEditor.stateStream] without polling.
class ProfileStore {
  final UserEditor editor;

  final ValueNotifier<ItemState<UserProfile>> state = ValueNotifier(ItemState.initial());
  StreamSubscription? _sub;
  bool _stopped = false;
  final void Function(UserProfile profile)? onChanged;

  ProfileStore(this.editor, {this.onChanged});

  UserProfile? get profile => state.value.data ?? editor.currentProfile;

  Future<void> start() async {
    _sub = editor.stateStream.listen((_) {
      final p = editor.currentProfile;
      if (p != null) {
        _set(ItemState.success(p));
      }
    });
    if (editor.currentProfile != null) {
      _set(ItemState.success(editor.currentProfile!));
    }
    await reload();
  }

  void stop() {
    _stopped = true;
    _sub?.cancel();
    state.dispose();
  }

  void _set(ItemState<UserProfile> next) {
    if (!_stopped) {
      state.value = next;
    }
    final loaded = next.data;
    if (!next.isLoading && !next.hasError && loaded != null) {
      onChanged?.call(loaded);
    }
  }

  Future<void> reload() async {
    _set(ItemState.loading(profile));
    try {
      final p = await editor.getProfile();
      _set(ItemState.success(p));
    } on AppError catch (error) {
      _set(ItemState.error(error, profile));
    }
  }

  Future<void> save(ProfileUpdate update) async {
    final p = await editor.updateProfile(update);
    _set(ItemState.success(p));
  }

  Future<void> changeAvatar(Uint8List image) async {
    final contentType = avatarContentType(image);
    final p = await editor.uploadAvatar(image, contentType);
    _set(ItemState.success(p));
  }

  Future<void> removeAvatar() async {
    final p = await editor.deleteAvatar();
    _set(ItemState.success(p));
  }
}
