import 'dart:async';
import 'package:flutter/foundation.dart';

import 'package:app/core/models/auth/auth_user.dart';
import 'package:app/core/models/auth/oauth_provider.dart';
import 'package:app/core/models/user/profile_update.dart';
import 'package:app/services/auth/stores/session_store.dart';

/// In-memory fake session store implementing [SessionStore] directly.
///
/// Contains zero timers, zero network calls, and zero external subscriptions.
class FakeSessionStore implements SessionStore {
  @override
  final ValueNotifier<SessionState> state;

  @override
  final Set<OAuthProvider> oauthProviders;

  @override
  final bool oauthPlatformSupported;

  bool isStarted = false;
  bool isStopped = false;

  FakeSessionStore({
    SessionState initialState = const SignedOut(),
    this.oauthProviders = const {},
    this.oauthPlatformSupported = false,
  }) : state = ValueNotifier<SessionState>(initialState);

  @override
  Future<void> start() async {
    isStarted = true;
  }

  @override
  void stop() {
    isStopped = true;
  }

  @override
  Future<void> login({required String email, required String password}) async {
    state.value = SignedIn(
      AuthSession(
        token: 'fake_jwt_token',
        expiresAt: DateTime.now().add(const Duration(days: 30)),
        user: AuthUser(
          publicId: 'usr_fake',
          displayName: email.split('@').first,
          email: email.trim(),
          emailVerified: true,
        ),
      ),
    );
  }

  @override
  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
    ProfileUpdate? profile,
  }) async {
    state.value = SignedIn(
      AuthSession(
        token: 'fake_jwt_token',
        expiresAt: DateTime.now().add(const Duration(days: 30)),
        user: AuthUser(
          publicId: 'usr_fake',
          displayName: displayName.trim(),
          email: email.trim(),
          emailVerified: true,
        ),
      ),
    );
    return true;
  }

  @override
  Future<void> signInWithProvider(OAuthProvider provider) async {
    await oauthLogin(
      provider: provider,
      code: 'fake_oauth_code',
      redirectUri: 'http://localhost/callback',
    );
  }

  @override
  Future<void> oauthLogin({
    required OAuthProvider provider,
    required String code,
    required String redirectUri,
  }) async {
    state.value = SignedIn(
      AuthSession(
        token: 'fake_oauth_token',
        expiresAt: DateTime.now().add(const Duration(days: 30)),
        user: const AuthUser(
          publicId: 'usr_oauth',
          displayName: 'OAuth User',
          email: 'oauth@example.com',
          emailVerified: true,
        ),
      ),
    );
  }

  @override
  Future<void> requestPasswordReset(String email) async {}

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await login(email: email, password: newPassword);
  }

  @override
  Future<void> logout() async {
    state.value = const SignedOut();
  }

  @override
  Future<void> verifyEmail(String code) async {
    final current = state.value;
    if (current is SignedIn) {
      state.value = SignedIn(
        current.session.copyWith(
          user: current.user.copyWith(emailVerified: true),
        ),
      );
    }
  }

  @override
  Future<void> resendVerificationCode() async {}
}