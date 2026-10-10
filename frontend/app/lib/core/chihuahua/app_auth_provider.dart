import 'dart:async';
import 'package:flutter/foundation.dart';

import 'package:app/core/models/auth/auth_user.dart';
import 'package:app/core/storage/token_storage_service.dart';
import 'package:app/globals/app_constants.dart';
import 'package:chihuahua/chihuahua.dart';

/// AppAuthProvider connects Flutter's SecureTokenStorage to Chihuahua's reactive authentication lifecycle.
class AppAuthProvider implements ChihuahuaAuthProvider {
  final TokenStorageService _storage;
  final StreamController<ChihuahuaAuthState> _stateController =
      StreamController<ChihuahuaAuthState>.broadcast();

  ChihuahuaAuthState _currentState = const AuthStateInitializing();
  String? _sessionToken;
  String? _userId;
  String? _clientId;
  AuthSession? _currentSession;
  ChihuahuaClient? _client;

  AppAuthProvider({TokenStorageService? storage})
      : _storage = storage ?? TokenStorageService();

  AuthSession? get currentSession => _currentSession;
  String? get clientId => _clientId;

  Future<void> init({String? devToken}) async {
    _clientId = await _storage.getClientId();
    if (_clientId == null || _clientId!.isEmpty) {
      final randSuffix = DateTime.now().microsecondsSinceEpoch.toRadixString(16);
      _clientId = 'cli-$randSuffix';
      await _storage.saveClientId(_clientId!);
    }

    final session = await _storage.readSession();
    if (session != null && session.token.isNotEmpty) {
      _currentSession = session;
      _sessionToken = session.token;
      _userId = session.user.publicId;
      _currentState = AuthStateAuthenticated(
        sessionToken: session.token,
        userId: session.user.publicId,
      );
    } else {
      final token = devToken ?? (kDebugMode ? AppConstants.devSessionToken : '');
      if (token.isNotEmpty) {
        final devSession = AuthSession(
          token: token,
          expiresAt: DateTime.now().add(const Duration(days: 1)),
          user: const AuthUser(
            publicId: '',
            displayName: 'dev',
            email: '',
            emailVerified: true,
          ),
        );
        _currentSession = devSession;
        _sessionToken = token;
        _userId = '';
        _currentState = AuthStateAuthenticated(
          sessionToken: token,
          userId: '',
        );
      } else {
        _currentSession = null;
        _currentState = const AuthStateUnauthenticated();
      }
    }
    _stateController.add(_currentState);
  }

  /// Marks a rejected or revoked token, immediately wiping credentials and notifying listeners.
  void rejectToken(String rejectedToken) {
    if (_sessionToken == rejectedToken) {
      _sessionToken = null;
      _userId = null;
      _clientId = null;
      _currentSession = null;
      _storage.clearToken();
      _currentState = const AuthStateUnauthenticated('rejected');
      _stateController.add(_currentState);
    }
  }

  /// Triggers Chihuahua's reactive login evaluation loop by emitting [AuthStatePendingLogin].
  /// Chihuahua client observes this state, connects the active transport, invokes
  /// [transport.authenticateWithCredentials], and settles the returned future.
  Future<void> login(String email, String password) async {
    final completer = Completer<void>();
    _currentState = AuthStatePendingLogin(
      (email, password),
      completer: completer,
    );
    _stateController.add(_currentState);

    try {
      await completer.future;
    } catch (e) {
      if (_currentState is! AuthStateUnauthenticated) {
        final reason = e is ChihuahuaException ? e.message : e.toString();
        _currentState = AuthStateUnauthenticated(reason);
        _stateController.add(_currentState);
      }
      rethrow;
    }
  }

  void attachClient(ChihuahuaClient client) {
    _client = client;
  }

  ChihuahuaClient? get client => _client;

  @override
  ChihuahuaAuthState get currentState => _currentState;

  @override
  Stream<ChihuahuaAuthState> get onAuthStateChanges => _stateController.stream;

  @override
  Future<bool> hasSessionToken() async {
    return _sessionToken != null && _sessionToken!.isNotEmpty;
  }

  @override
  Future<String?> getSessionToken() async {
    return _sessionToken;
  }

  @override
  Future<String?> getClientId() async {
    return _clientId;
  }

  @override
  Future<String?> getUserId() async {
    return _userId;
  }

  @override
  Future<void> setSessionToken(
    String sessionToken, {
    String? userId,
    String? clientId,
  }) async {
    _sessionToken = sessionToken.isNotEmpty ? sessionToken : null;
    _userId = userId;
    if (clientId != null && clientId.isNotEmpty) {
      _clientId = clientId;
      await _storage.saveClientId(clientId);
    }

    if (_sessionToken != null) {
      await _storage.saveToken(_sessionToken!);
      var existing = await _storage.readSession();
      if (existing == null || existing.token != _sessionToken) {
        existing = AuthSession(
          token: _sessionToken!,
          expiresAt: DateTime.now().add(const Duration(days: 30)),
          user: AuthUser(
            publicId: _userId ?? '',
            displayName: '',
            email: '',
            emailVerified: true,
          ),
        );
        await _storage.saveSession(existing);
      }
      _currentSession = existing;
      _currentState = AuthStateAuthenticated(
        sessionToken: _sessionToken!,
        userId: _userId,
      );
    } else {
      await _storage.clearToken();
      _currentSession = null;
      _currentState = const AuthStateUnauthenticated();
    }
    _stateController.add(_currentState);
  }

  /// Updates or saves a full domain session with user details.
  Future<void> updateSession(AuthSession session) async {
    _currentSession = session;
    _sessionToken = session.token;
    _userId = session.user.publicId;
    await _storage.saveSession(session);
    _currentState = AuthStateAuthenticated(
      sessionToken: session.token,
      userId: session.user.publicId,
    );
    _stateController.add(_currentState);
  }

  @override
  Future<void> clearSessionToken() async {
    _sessionToken = null;
    _userId = null;
    _clientId = null;
    _currentSession = null;
    await _storage.clearToken();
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
