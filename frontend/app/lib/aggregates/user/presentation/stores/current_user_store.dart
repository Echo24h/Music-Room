import 'package:flutter/foundation.dart';
import 'package:chihuahua/chihuahua.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/mapping/user.mapping.dart';
import 'package:app/core/models/user/user_profile.dart';
import 'package:app/services/auth/stores/session_store.dart';
import 'package:app/gen/chihuahua/v1/chihuahua.event.dart' as app_events;
import 'package:app/gen/music_room/v1/services/user_service.pb.dart' as $user_pb;

/// The signed-in user's own profile, for what every tab shows of it (the
/// picture and name in the top bar).
///
/// Driven directly by Chihuahua without legacy UserApi.
class CurrentUserStore {
  final ChihuahuaClient _client;
  final SessionStore _session;

  final ValueNotifier<UserProfile?> profile = ValueNotifier(null);
  String? _loadedFor;
  bool _stopped = false;

  CurrentUserStore(this._client, this._session);

  void start() {
    _session.state.addListener(_onSession);
    _onSession();
  }

  void stop() {
    _stopped = true;
    _session.state.removeListener(_onSession);
    profile.dispose();
  }

  void update(UserProfile next) {
    if (!_stopped && next.publicId == _currentUserId) {
      profile.value = next;
    }
  }

  String? get _currentUserId => switch (_session.state.value) {
        SignedIn(:final user) when user.emailVerified => user.publicId,
        _ => null,
      };

  void _onSession() {
    final userId = _currentUserId;
    if (userId == _loadedFor) {
      return;
    }
    _loadedFor = userId;
    profile.value = null;
    if (userId != null) {
      _load(userId);
    }
  }

  Future<void> _load(String userId) async {
    try {
      final req = $user_pb.GetUserRequest(
        publicId: userId,
        viewerPublicId: userId,
      );
      final (response, _) = await _client.commandContext.call<$user_pb.GetUserRequest, $user_pb.GetUserResponse>(
        event: app_events.EventRegistry.userService_getUser,
        request: req,
      );
      if (!_stopped && _loadedFor == userId) {
        profile.value = response.user.toDomain();
      }
    } on AppError {
      // Best effort
    } catch (_) {
      // Best effort
    }
  }
}
