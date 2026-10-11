import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:chihuahua/chihuahua.dart';

import 'package:app/core/chihuahua/app_auth_provider.dart';
import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/auth/auth_user.dart';
import 'package:app/core/models/auth/oauth_provider.dart';
import 'package:app/core/models/user/profile_update.dart';
import 'package:app/core/storage/token_storage_service.dart';
import 'package:app/services/auth/widgets/oauth_browser_flow.dart';
import 'package:app/aggregates/user/domain/user.dart';
import 'package:app/gen/chihuahua/v1/chihuahua.event.dart' as app_events;
import 'package:app/gen/music_room/v1/services/auth_service.pb.dart' as $auth_pb;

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

/// Chihuahua-native session store managing user authentication and active credentials.
/// Replaces legacy gRPC command and source layers.
class SessionStore {
  final AppAuthProvider _authProvider;
  final ChihuahuaClient _client;
  final TokenStorageService _storage;
  final UserEditor? _userEditor;
  final OAuthBrowserFlow? _oauth;

  StreamSubscription<ChihuahuaAuthState>? _authSubscription;
  final ValueNotifier<SessionState> state = ValueNotifier(const SignedOut());

  SessionStore({
    required AppAuthProvider authProvider,
    required ChihuahuaClient client,
    TokenStorageService? storage,
    UserEditor? userEditor,
    OAuthBrowserFlow? oauth,
  })  : _authProvider = authProvider,
        _client = client,
        _storage = storage ?? TokenStorageService(),
        _userEditor = userEditor,
        _oauth = oauth;

  /// Providers this build can sign in with: a client ID is configured and the
  /// platform can catch the redirect.
  Set<OAuthProvider> get oauthProviders => _oauth?.config.availableProviders ?? const {};

  /// False on platforms where the browser step is not wired (web, Windows, Linux).
  bool get oauthPlatformSupported => _oauth?.config.platformSupported ?? false;

  /// Initializes reactive session state from persistent storage and connects Chihuahua auth.
  Future<void> start() async {
    _authSubscription = _authProvider.onAuthStateChanges.listen((authState) {
      if (authState is AuthStateAuthenticated) {
        final current = _authProvider.currentSession;
        if (current != null) {
          state.value = SignedIn(current);
        }
      } else if (authState is AuthStateUnauthenticated) {
        state.value = SignedOut(expired: authState.reason == 'rejected');
      }
    });

    final existingSession = await _storage.readSession();
    if (existingSession != null) {
      state.value = SignedIn(existingSession);
    } else if (_authProvider.currentSession != null) {
      state.value = SignedIn(_authProvider.currentSession!);
    } else {
      state.value = const SignedOut();
    }
  }

  void stop() {
    _authSubscription?.cancel();
    state.dispose();
  }

  SignedIn? get _signedIn => switch (state.value) {
        final SignedIn s => s,
        SignedOut() => null,
      };

  /// Dispatches email + password login through Chihuahua transport.
  Future<void> login({required String email, required String password}) async {
    await _authProvider.login(email.trim(), password);
    final session = _authProvider.currentSession ?? await _storage.readSession();
    if (session != null) {
      state.value = SignedIn(session);
    }
  }

  /// Registers a new user account through Chihuahua's native client, then signs in.
  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
    ProfileUpdate? profile,
  }) async {
    await _client.register(
      email: email.trim(),
      password: password,
      displayName: displayName.trim(),
    );

    // Immediately sign in with the new credentials
    await login(email: email, password: password);

    var profileSaved = true;
    if (profile != null && !profile.isEmpty && _userEditor != null) {
      try {
        await _userEditor.updateProfile(profile);
      } catch (error) {
        debugPrint('Register: account created, profile not saved: $error');
        profileSaved = false;
      }
    }
    return profileSaved;
  }

  /// "Sign in with [provider]": opens web browser, then exchanges code with Chihuahua.
  Future<void> signInWithProvider(OAuthProvider provider) async {
    final oauth = _oauth;
    if (oauth == null) {
      throw OAuthFailedError('${provider.label} sign-in is not set up');
    }
    final authorization = await oauth.authorize(provider);
    await oauthLogin(
      provider: provider,
      code: authorization.code,
      redirectUri: authorization.redirectUri,
    );
  }

  /// Signs in with an OAuth authorization code through Chihuahua.
  Future<void> oauthLogin({
    required OAuthProvider provider,
    required String code,
    required String redirectUri,
  }) async {
    final response = await _client.oAuthLogin(
      provider: provider.wireName,
      code: code,
      redirectUri: redirectUri,
    );

    final session = AuthSession(
      token: response.sessionToken,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(
        response.hasExpiresAt() ? response.expiresAt.toInt() * 1000 : DateTime.now().add(const Duration(days: 30)).millisecondsSinceEpoch,
      ),
      user: AuthUser(
        publicId: response.hasUserId() ? response.userId : '',
        displayName: response.hasDisplayName() ? response.displayName : '',
        email: response.hasEmail() ? response.email : '',
        emailVerified: response.hasEmailVerified() ? response.emailVerified : true,
      ),
    );
    await _authProvider.updateSession(session);
    state.value = SignedIn(session);
  }

  /// Emails a reset code via Chihuahua.
  Future<void> requestPasswordReset(String email) async {
    await _client.requestPasswordReset(email: email.trim());
  }

  /// Sets new password and signs in via Chihuahua.
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await _client.resetPassword(
      email: email.trim(),
      code: code.trim(),
      newPassword: newPassword,
    );
    await login(email: email, password: newPassword);
  }

  /// Logs out through Chihuahua, evicts local tokens and signs out.
  Future<void> logout() async {
    try {
      await _client.logout();
    } catch (e) {
      debugPrint('Chihuahua logout warning: $e');
    }
    await _authProvider.clearSessionToken();
    state.value = const SignedOut();
  }

  /// Verifies email code using Chihuahua commandContext unary call.
  Future<void> verifyEmail(String code) async {
    try {
      await _client.commandContext.call<$auth_pb.VerifyEmailRequest, $auth_pb.VerifyEmailResponse>(
        event: app_events.EventRegistry.authService_verifyEmail,
        request: $auth_pb.VerifyEmailRequest(code: code.trim()),
      );
    } on PreconditionFailedError {
      // Already verified
    }
    await _markVerified();
  }

  /// Resends email verification code using Chihuahua commandContext unary call.
  Future<void> resendVerificationCode() async {
    try {
      await _client.commandContext.call<$auth_pb.RequestEmailVerificationRequest, $auth_pb.RequestEmailVerificationResponse>(
        event: app_events.EventRegistry.authService_requestEmailVerification,
        request: $auth_pb.RequestEmailVerificationRequest(),
      );
    } on PreconditionFailedError {
      await _markVerified();
    }
  }

  Future<void> _markVerified() async {
    final current = _signedIn;
    if (current == null) return;
    final verifiedUser = current.user.copyWith(emailVerified: true);
    final updatedSession = current.session.copyWith(user: verifiedUser);
    await _authProvider.updateSession(updatedSession);
    state.value = SignedIn(updatedSession);
  }
}
