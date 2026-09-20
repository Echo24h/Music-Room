import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/auth/auth_user.dart';
import 'package:app/features/auth/data/auth_source.dart';

/// In-memory [AuthApi]: records calls, and throws whatever a test queues.
class FakeAuthApi implements AuthApi {
  final List<String> calls = [];
  final Map<String, AppError> failures = {};
  bool emailVerified = false;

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
    return AuthSession(
      token: 'token-$email',
      expiresAt: DateTime.now().add(const Duration(days: 30)),
      user: AuthUser(
        publicId: 'u-1',
        displayName: 'neo',
        email: email,
        emailVerified: emailVerified,
      ),
    );
  }

  @override
  Future<void> logout() async => _call('logout');

  @override
  Future<void> requestEmailVerification() async => _call('requestEmailVerification');

  @override
  Future<void> verifyEmail(String code) async => _call('verifyEmail');
}
