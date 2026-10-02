import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/auth/auth_user.dart';
import 'package:app/core/models/auth/oauth_provider.dart';
import 'package:app/core/models/user/profile_update.dart';
import 'package:app/features/auth/data/auth_source.dart';
import 'package:app/features/user/data/user_source.dart';

/// In-memory [AuthApi]: records calls, and throws whatever a test queues.
class FakeAuthApi implements AuthApi {
  final List<String> calls = [];
  final Map<String, AppError> failures = {};
  bool emailVerified = false;

  /// The arguments of the last [oauthLogin] call.
  ({OAuthProvider provider, String code, String redirectUri})? lastOAuth;

  void _call(String name) {
    calls.add(name);
    final failure = failures[name];
    if (failure != null) {
      throw failure;
    }
  }

  @override
  Future<void> register({
    required String email,
    required String password,
    required String displayName,
  }) async =>
      _call('register');

  @override
  Future<AuthSession> login({required String email, required String password}) async {
    _call('login');
    return _session(email);
  }

  AuthSession _session(String email) => AuthSession(
      token: 'token-$email',
      expiresAt: DateTime.now().add(const Duration(days: 30)),
      user: AuthUser(
        publicId: 'u-1',
        displayName: 'neo',
        email: email,
        emailVerified: emailVerified,
      ),
    );

  @override
  Future<void> logout() async => _call('logout');

  @override
  Future<void> requestEmailVerification() async => _call('requestEmailVerification');

  @override
  Future<void> verifyEmail(String code) async => _call('verifyEmail');

  @override
  Future<AuthSession> oauthLogin({
    required OAuthProvider provider,
    required String code,
    required String redirectUri,
  }) async {
    _call('oauthLogin');
    lastOAuth = (provider: provider, code: code, redirectUri: redirectUri);
    return _session('${provider.wireName}@example.test');
  }

  @override
  Future<void> requestPasswordReset(String email) async => _call('requestPasswordReset');

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async =>
      _call('resetPassword');
}

/// In-memory [UserApi]. [calls] is shared with a [FakeAuthApi] when a test
/// cares about the order across both.
class FakeUserApi implements UserApi {
  final List<String> calls;
  AppError? failure;
  final List<(String, ProfileUpdate)> updates = [];

  FakeUserApi([List<String>? calls]) : calls = calls ?? [];

  @override
  Future<void> updateProfile(String userPublicId, ProfileUpdate profile) async {
    calls.add('updateProfile');
    if (failure != null) {
      throw failure!;
    }
    updates.add((userPublicId, profile));
  }
}
