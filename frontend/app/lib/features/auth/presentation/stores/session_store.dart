import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:grpc/grpc.dart' show GrpcError, StatusCode;

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/auth/auth_user.dart';
import 'package:app/core/chihuahua/app_auth_provider.dart';
import 'package:app/gen/music_room/v1/services/auth_service.pbgrpc.dart';
import 'package:chihuahua/chihuahua.dart';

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

/// Global store for the session. Built in main.dart above the router.
///
/// Driven directly by [AppAuthProvider] and [ChihuahuaClient].
class SessionStore {
  final AppAuthProvider _authProvider;
  final ChihuahuaClient? _client;
  final AuthServiceClient? _authServiceClient;

  StreamSubscription<ChihuahuaAuthState>? _authSubscription;
  final ValueNotifier<SessionState> state = ValueNotifier(const SignedOut());

  SessionStore({
    required AppAuthProvider authProvider,
    ChihuahuaClient? client,
    AuthServiceClient? authServiceClient,
  })  : _authProvider = authProvider,
        _client = client,
        _authServiceClient = authServiceClient;

  /// Restores the stored session and begins listening to auth state transitions.
  Future<void> start({String? devToken}) async {
    await _authProvider.init(devToken: devToken);
    final session = _authProvider.currentSession;
    state.value = session == null ? const SignedOut() : SignedIn(session);

    _authSubscription?.cancel();
    _authSubscription = _authProvider.onAuthStateChanges.listen((authState) {
      if (authState is AuthStateUnauthenticated) {
        final wasSignedIn = state.value is SignedIn;
        state.value = SignedOut(expired: wasSignedIn && authState.reason != null);
      } else if (authState is AuthStateAuthenticated) {
        final session = _authProvider.currentSession;
        if (session != null && state.value != SignedIn(session)) {
          state.value = SignedIn(session);
        }
      }
    });
  }

  void stop() {
    _authSubscription?.cancel();
    _authSubscription = null;
    state.dispose();
  }

  SignedIn? get _signedIn => switch (state.value) {
        final SignedIn s => s,
        SignedOut() => null,
      };

  /// Dispatches login through Chihuahua's reactive AuthStatePendingLogin pipeline.
  Future<void> login({required String email, required String password}) async {
    final cleanEmail = email.trim();
    try {
      await _authProvider.login(cleanEmail, password);
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(e.toString(), originalError: e);
    }

    final session = _authProvider.currentSession ??
        AuthSession(
          token: await _authProvider.getSessionToken() ?? '',
          expiresAt: DateTime.now().add(const Duration(days: 30)),
          user: AuthUser(
            publicId: await _authProvider.getUserId() ?? '',
            displayName: cleanEmail.split('@').first,
            email: cleanEmail,
            emailVerified: false,
          ),
        );
    await _authProvider.updateSession(session);
    state.value = SignedIn(session);
  }

  /// Registers a new user account with Chihuahua, then logs in with the credentials.
  Future<void> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final cleanEmail = email.trim();
    final cleanName = displayName.trim();

    if (_client != null) {
      try {
        await _client.register(
          email: cleanEmail,
          password: password,
          displayName: cleanName,
        );
      } catch (e) {
        if (e is AppError) rethrow;
        throw UnknownError(e.toString(), originalError: e);
      }
    }

    await login(email: cleanEmail, password: password);

    if (state.value is SignedIn) {
      final current = (state.value as SignedIn).session;
      final updated = current.copyWith(
        user: current.user.copyWith(displayName: cleanName),
      );
      await _authProvider.updateSession(updated);
      state.value = SignedIn(updated);
    }
  }

  /// Revokes server session if client is attached, and wipes local authentication.
  Future<void> logout() async {
    try {
      if (_client != null) {
        await _client.logout();
      }
    } catch (e) {
      debugPrint('Logout: server call failed, clearing locally: $e');
    } finally {
      await _authProvider.clearSessionToken();
      state.value = const SignedOut();
    }
  }

  Future<void> verifyEmail(String code) async {
    if (_authServiceClient != null) {
      try {
        await _authServiceClient.verifyEmail(
          VerifyEmailRequest(code: code.trim()),
        );
      } on GrpcError catch (e) {
        if (e.code == StatusCode.failedPrecondition) {
          // Already verified
        } else {
          rethrow;
        }
      }
    }
    await _markVerified();
  }

  Future<void> resendVerificationCode() async {
    if (_authServiceClient != null) {
      try {
        await _authServiceClient.requestEmailVerification(
          RequestEmailVerificationRequest(),
        );
      } on GrpcError catch (e) {
        if (e.code == StatusCode.failedPrecondition) {
          // Already verified
        } else {
          rethrow;
        }
      }
    }
    await _markVerified();
  }

  Future<void> _markVerified() async {
    final current = _signedIn;
    if (current == null) {
      return;
    }
    final updated = current.session.copyWith(
      user: current.session.user.copyWith(emailVerified: true),
    );
    await _authProvider.updateSession(updated);
    state.value = SignedIn(updated);
  }
}
