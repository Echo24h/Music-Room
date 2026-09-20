import 'package:flutter/foundation.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/auth/auth_user.dart';
import 'package:app/core/network/auth/session_credentials.dart';
import 'package:app/features/auth/data/session_repository.dart';

/// Who is using the app. The router redirects on it (globals/app_router.dart).
@immutable
sealed class SessionState {
  const SessionState();
}

final class SignedOut extends SessionState {
  /// True when the server ended the session (expired, idle, revoked) rather
  /// than the user logging out, so the login page can say why.
  final bool expired;

  const SignedOut({this.expired = false});

  @override
  bool operator ==(Object other) => other is SignedOut && other.expired == expired;

  @override
  int get hashCode => expired.hashCode;
}

final class SignedIn extends SessionState {
  final AuthSession session;

  const SignedIn(this.session);

  AuthUser get user => session.user;

  @override
  bool operator ==(Object other) =>
      other is SignedIn && other.session.token == session.token && other.user == user;

  @override
  int get hashCode => Object.hash(session.token, user);
}

/// Global store for the session. Built in main.dart above the router, since
/// every page depends on it (see the note in globals/app_router.dart).
///
/// Methods throw [AppError] on failure and leave [state] untouched; the page
/// that called them shows the error.
class SessionStore {
  final SessionRepository _repository;
  final SessionCredentials _credentials;

  final ValueNotifier<SessionState> state = ValueNotifier(const SignedOut());

  SessionStore(this._repository, this._credentials);

  /// Restores the stored session. Await it before building the router, so
  /// the first redirect already knows whether someone is signed in.
  Future<void> start() async {
    _credentials.onRejected = (_) => _expire();
    final session = await _repository.restore();
    state.value = session == null ? const SignedOut() : SignedIn(session);
  }

  void stop() {
    _credentials.onRejected = null;
    state.dispose();
  }

  SignedIn? get _signedIn => switch (state.value) {
        final SignedIn s => s,
        SignedOut() => null,
      };

  Future<void> login({required String email, required String password}) async {
    final session = await _repository.login(email: email.trim(), password: password);
    state.value = SignedIn(session);
  }

  Future<void> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final session = await _repository.register(
      email: email.trim(),
      password: password,
      displayName: displayName.trim(),
    );
    state.value = SignedIn(session);
  }

  Future<void> logout() async {
    await _repository.logout();
    state.value = const SignedOut();
  }

  Future<void> verifyEmail(String code) async {
    try {
      await _repository.verifyEmail(code.trim());
    } on PreconditionFailedError {
      // Already verified (another device, or a double tap): the goal is met.
    }
    await _markVerified();
  }

  Future<void> resendVerificationCode() async {
    try {
      await _repository.requestEmailVerification();
    } on PreconditionFailedError {
      // The server says the email is already verified: this copy was stale.
      await _markVerified();
    }
  }

  Future<void> _markVerified() async {
    final current = _signedIn;
    if (current == null) {
      return;
    }
    state.value = SignedIn(await _repository.markEmailVerified(current.session));
  }

  Future<void> _expire() async {
    if (_signedIn == null) {
      return;
    }
    await _repository.forget();
    state.value = const SignedOut(expired: true);
  }
}
