import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/network/auth/session_credentials.dart';
import 'package:app/features/auth/auth_repository.dart';
import 'package:app/features/auth/data/session_repository.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';

import '../mocks/mock_flutter_secure_storage.dart';
import 'fake_auth_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAuthApi api;
  late SessionCredentials credentials;
  late TokenStorageService storage;

  SessionStore newStore({String devToken = ''}) => SessionStore(
        SessionRepository(
          api: api,
          storage: storage,
          credentials: credentials,
          devSessionToken: devToken,
        ),
        credentials,
      );

  setUp(() {
    FlutterSecureStoragePlatform.instance = FakeFlutterSecureStoragePlatform();
    api = FakeAuthApi();
    credentials = SessionCredentials();
    storage = TokenStorageService();
  });

  test('starts signed out with nothing stored', () async {
    final store = newStore();
    await store.start();

    expect(store.state.value, const SignedOut());
    expect(credentials.token, isNull);
  });

  test('login signs in, persists the session and arms the interceptor', () async {
    final store = newStore();
    await store.start();

    await store.login(email: ' neo@example.test ', password: 'password1234');

    final state = store.state.value as SignedIn;
    expect(state.user.email, 'neo@example.test'); // trimmed
    expect(credentials.token, 'token-neo@example.test');
    expect((await storage.readSession())?.token, 'token-neo@example.test');
  });

  test('a restart restores the stored session', () async {
    await (newStore()..start()).login(email: 'neo@example.test', password: 'password1234');

    final restarted = newStore();
    await restarted.start();

    expect(restarted.state.value, isA<SignedIn>());
    expect(credentials.token, 'token-neo@example.test');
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

    expect(api.calls, ['register', 'login']);
    expect((store.state.value as SignedIn).user.emailVerified, isFalse);
  });

  test('a failed login leaves the state alone and rethrows', () async {
    final store = newStore();
    await store.start();
    api.failures['login'] = const UnauthorizedError('invalid credentials');

    await expectLater(
      store.login(email: 'neo@example.test', password: 'nope'),
      throwsA(isA<UnauthorizedError>()),
    );
    expect(store.state.value, const SignedOut());
    expect(credentials.token, isNull);
  });

  test('logout clears everything even when the server call fails', () async {
    final store = newStore();
    await store.start();
    await store.login(email: 'neo@example.test', password: 'password1234');
    api.failures['logout'] = const NetworkError('offline');

    await store.logout();

    expect(store.state.value, const SignedOut());
    expect(credentials.token, isNull);
    expect(await storage.getToken(), isNull);
  });

  test('a server rejection signs out and says the session expired', () async {
    final store = newStore();
    await store.start();
    await store.login(email: 'neo@example.test', password: 'password1234');

    credentials.reject('token-neo@example.test');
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

  test('"already verified" from the server counts as verified', () async {
    final store = newStore();
    await store.start();
    await store.login(email: 'neo@example.test', password: 'password1234');
    api.failures['requestEmailVerification'] = const PreconditionFailedError('already verified');

    await store.resendVerificationCode();

    expect((store.state.value as SignedIn).user.emailVerified, isTrue);
  });

  test('a wrong code leaves the email unverified', () async {
    final store = newStore();
    await store.start();
    await store.login(email: 'neo@example.test', password: 'password1234');
    api.failures['verifyEmail'] = const InvalidInputError('invalid code');

    await expectLater(store.verifyEmail('000000'), throwsA(isA<InvalidInputError>()));
    expect((store.state.value as SignedIn).user.emailVerified, isFalse);
  });

  test('the dev token signs in when nothing is stored', () async {
    final store = newStore(devToken: 'dev-token');
    await store.start();

    expect(store.state.value, isA<SignedIn>());
    expect(credentials.token, 'dev-token');
  });
}
