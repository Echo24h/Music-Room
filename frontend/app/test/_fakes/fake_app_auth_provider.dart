import 'dart:async';
import 'package:app/core/chihuahua/app_auth_provider.dart';
import 'package:app/core/models/auth/auth_user.dart';
import 'package:chihuahua/chihuahua.dart';

/// In-memory fake implementing [AppAuthProvider] directly.
///
/// Operates without persistent storage, gRPC loops, or pending background timers.
class FakeAppAuthProvider implements AppAuthProvider {
  final StreamController<ChihuahuaAuthState> _stateController =
      StreamController<ChihuahuaAuthState>.broadcast();

  ChihuahuaAuthState _currentState;
  AuthSession? _currentSession;
  String? _clientId;
  ChihuahuaClient? _client;

  FakeAppAuthProvider({
    AuthSession? initialSession,
    String? clientId = 'fake-client-id',
  })  : _currentSession = initialSession,
        _clientId = clientId,
        _currentState = initialSession != null
            ? AuthStateAuthenticated(
                sessionToken: initialSession.token,
                userId: initialSession.user.publicId,
              )
            : const AuthStateUnauthenticated();

  @override
  AuthSession? get currentSession => _currentSession;

  @override
  String? get clientId => _clientId;

  @override
  ChihuahuaClient? get client => _client;

  @override
  ChihuahuaAuthState get currentState => _currentState;

  @override
  Stream<ChihuahuaAuthState> get onAuthStateChanges => _stateController.stream;

  @override
  Future<void> init({String? devToken}) async {
    _stateController.add(_currentState);
  }

  @override
  void attachClient(ChihuahuaClient client) {
    _client = client;
  }

  @override
  Future<bool> hasSessionToken() async {
    return _currentSession?.token.isNotEmpty ?? false;
  }

  @override
  Future<String?> getSessionToken() async {
    return _currentSession?.token;
  }

  @override
  Future<String?> getClientId() async {
    return _clientId;
  }

  @override
  Future<String?> getUserId() async {
    return _currentSession?.user.publicId;
  }

  @override
  Future<void> login(String email, String password) async {
    final session = AuthSession(
      token: 'fake_jwt_token',
      expiresAt: DateTime.now().add(const Duration(days: 30)),
      user: AuthUser(
        publicId: 'usr_fake',
        displayName: email.split('@').first,
        email: email.trim(),
        emailVerified: true,
      ),
    );
    await updateSession(session);
  }

  @override
  void rejectToken(String rejectedToken) {
    if (_currentSession?.token == rejectedToken) {
      _currentSession = null;
      _currentState = const AuthStateUnauthenticated('rejected');
      _stateController.add(_currentState);
    }
  }

  @override
  Future<void> setSessionToken(
    String sessionToken, {
    String? userId,
    String? clientId,
  }) async {
    if (clientId != null && clientId.isNotEmpty) {
      _clientId = clientId;
    }

    if (sessionToken.isNotEmpty) {
      _currentSession = AuthSession(
        token: sessionToken,
        expiresAt: DateTime.now().add(const Duration(days: 30)),
        user: AuthUser(
          publicId: userId ?? '',
          displayName: '',
          email: '',
          emailVerified: true,
        ),
      );
      _currentState = AuthStateAuthenticated(
        sessionToken: sessionToken,
        userId: userId,
      );
    } else {
      _currentSession = null;
      _currentState = const AuthStateUnauthenticated();
    }
    _stateController.add(_currentState);
  }

  @override
  Future<void> updateSession(AuthSession session) async {
    _currentSession = session;
    _currentState = AuthStateAuthenticated(
      sessionToken: session.token,
      userId: session.user.publicId,
    );
    _stateController.add(_currentState);
  }

  @override
  Future<void> clearSessionToken() async {
    _currentSession = null;
    _currentState = const AuthStateUnauthenticated();
    _stateController.add(_currentState);
  }

  @override
  Future<void> dispose() async {
    if (!_stateController.isClosed) {
      await _stateController.close();
    }
  }
}