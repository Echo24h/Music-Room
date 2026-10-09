import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/auth/auth_user.dart';
import 'package:app/core/chihuahua/app_auth_provider.dart';
import 'package:app/features/auth/auth_repository.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:chihuahua/chihuahua.dart';
import 'package:gooddogs/gooddogs/v1/gooddogs.pb.dart' as gooddogs;

import '../mocks/mock_flutter_secure_storage.dart';

class TestAppAuthProvider extends AppAuthProvider {
  final List<String> calls = [];
  final Map<String, Object> failures = {};
  bool emailVerified = false;

  TestAppAuthProvider({super.storage});

  @override
  Future<void> login(String email, String password) async {
    calls.add('login');
    final failure = failures['login'];
    if (failure != null) {
      if (failure is Exception || failure is Error) {
        throw failure;
      }
      throw UnknownError(failure.toString());
    }

    final cleanEmail = email.trim();
    final token = 'token-$cleanEmail';
    final user = AuthUser(
      publicId: 'u-1',
      displayName: cleanEmail.split('@').first,
      email: cleanEmail,
      emailVerified: emailVerified,
    );
    final session = AuthSession(
      token: token,
      expiresAt: DateTime.now().add(const Duration(days: 30)),
      user: user,
    );
    await updateSession(session);
  }
}

class TestClientWrapper implements ChihuahuaClient {
  final List<String> calls = [];
  final Map<String, Object> failures = {};

  @override
  Future<gooddogs.RegisterResponse> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    calls.add('register');
    final failure = failures['register'];
    if (failure != null) {
      if (failure is Exception || failure is Error) {
        throw failure;
      }
      throw UnknownError(failure.toString());
    }
    return gooddogs.RegisterResponse(userId: 'u-1', email: email);
  }

  @override
  Future<gooddogs.LogoutResponse> logout() async {
    calls.add('logout');
    final failure = failures['logout'];
    if (failure != null) {
      if (failure is Exception || failure is Error) {
        throw failure;
      }
      throw UnknownError(failure.toString());
    }
    return gooddogs.LogoutResponse();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestAppAuthProvider authProvider;
  late TestClientWrapper client;
  late TokenStorageService storage;

  SessionStore newStore({String devToken = ''}) {
    final store = SessionStore(
      authProvider: authProvider,
      client: client,
    );
    return store;
  }

  setUp(() {
    FlutterSecureStoragePlatform.instance = FakeFlutterSecureStoragePlatform();
    storage = TokenStorageService();
    authProvider = TestAppAuthProvider(storage: storage);
    client = TestClientWrapper();
  });

  test('starts signed out with nothing stored', () async {
    final store = newStore();
    await store.start();

    expect(store.state.value, const SignedOut());
    expect(await authProvider.getSessionToken(), isNull);
  });

  test('login signs in, persists the session and notifies listeners', () async {
    final store = newStore();
    await store.start();

    await store.login(email: ' neo@example.test ', password: 'password1234');

    final state = store.state.value as SignedIn;
    expect(state.user.email, 'neo@example.test'); // trimmed
    expect(await authProvider.getSessionToken(), 'token-neo@example.test');
    expect((await storage.readSession())?.token, 'token-neo@example.test');
  });

  test('a restart restores the stored session', () async {
    await (newStore()..start()).login(email: 'neo@example.test', password: 'password1234');

    final restarted = newStore();
    await restarted.start();

    expect(restarted.state.value, isA<SignedIn>());
    expect(await authProvider.getSessionToken(), 'token-neo@example.test');
  });

  test('an absolutely expired stored session is dropped at startup', () async {
    await (newStore()..start()).login(email: 'neo@example.test', password: 'password1234');
    final stored = await storage.readSession();
    expect(stored, isNotNull);

    expect(await storage.readSession(now: DateTime.now().add(const Duration(days: 31))), isNull);
    expect(await storage.getToken(), isNull);
  });

  test('register creates the account then logs in', () async {
    final store = newStore();
    await store.start();

    await store.register(email: 'neo@example.test', password: 'password1234', displayName: 'neo');

    expect(client.calls, ['register']);
    expect(authProvider.calls, ['login']);
    expect((store.state.value as SignedIn).user.emailVerified, isFalse);
  });

  test('a failed login leaves the state alone and rethrows', () async {
    final store = newStore();
    await store.start();
    authProvider.failures['login'] = const UnauthorizedError('invalid credentials');

    await expectLater(
      store.login(email: 'neo@example.test', password: 'nope'),
      throwsA(isA<UnauthorizedError>()),
    );
    expect(store.state.value, const SignedOut());
    expect(await authProvider.getSessionToken(), isNull);
  });

  test('logout clears everything even when the server call fails', () async {
    final store = newStore();
    await store.start();
    await store.login(email: 'neo@example.test', password: 'password1234');
    client.failures['logout'] = const NetworkError('offline');

    await store.logout();

    expect(store.state.value, const SignedOut());
    expect(await authProvider.getSessionToken(), isNull);
    expect(await storage.getToken(), isNull);
  });

  test('a server rejection signs out and says the session expired', () async {
    final store = newStore();
    await store.start();
    await store.login(email: 'neo@example.test', password: 'password1234');

    authProvider.rejectToken('token-neo@example.test');
    await pumpEventQueue();

    expect(store.state.value, const SignedOut(expired: true));
    expect(await storage.getToken(), isNull);
  });

  test('verifying the email updates and persists the session', () async {
    final store = newStore();
    await store.start();
    await store.login(email: 'neo@example.test', password: 'password1234');

    await store.verifyEmail(' 123456 ');

    expect((store.state.value as SignedIn).user.emailVerified, isTrue);
    expect((await storage.readSession())?.user.emailVerified, isTrue);
  });

  test('the dev token signs in when nothing is stored', () async {
    final store = newStore();
    await store.start(devToken: 'dev-token');

    expect(store.state.value, isA<SignedIn>());
    expect(await authProvider.getSessionToken(), 'dev-token');
  });
}
