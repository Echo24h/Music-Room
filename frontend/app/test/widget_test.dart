import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/auth/oauth_provider.dart';
import 'package:app/core/network/app_network.dart';
import 'package:app/features/auth/auth_repository.dart';
import 'package:app/features/auth/data/oauth_browser_flow.dart';
import 'package:app/features/auth/data/session_repository.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/globals/app_router.dart';
import 'package:app/main.dart';
import 'package:app/pages/forgot_password_page.dart';
import 'package:app/pages/login_page.dart';
import 'package:app/pages/register_page.dart';
import 'package:app/pages/verify_email_page.dart';

import 'auth/fake_auth_api.dart';
import 'mocks/mock_flutter_secure_storage.dart';

void main() {
  late FakeAuthApi api;
  late AppNetwork appNetwork;
  late FakeUserApi users;
  late SessionStore store;

  // Connected once, in a zone that swallows its errors: AppNetwork.connect
  // also opens a WebSocket to localhost:8080, and with no backend that fails
  // asynchronously, inside whichever test happens to be running. Nothing here
  // uses the network (the fakes replace it), only its SessionCredentials.
  setUpAll(() async {
    final connected = Completer<AppNetwork>();
    runZonedGuarded(
      () => AppNetwork.connect().then(connected.complete),
      (error, _) => debugPrint('Test network (no backend, expected): $error'),
    );
    appNetwork = await connected.future;
  });

  SessionStore newStore({OAuthBrowserFlow? oauth}) => SessionStore(
        SessionRepository(
          api: api,
          storage: TokenStorageService(),
          credentials: appNetwork.credentials,
          devSessionToken: '',
        ),
        appNetwork.credentials,
        users: users,
        oauth: oauth,
      );

  setUp(() async {
    FlutterSecureStoragePlatform.instance = FakeFlutterSecureStoragePlatform();
    api = FakeAuthApi();
    users = FakeUserApi(api.calls);
    appNetwork.credentials.clear();
    store = SessionStore(
      SessionRepository(
        api: api,
        storage: TokenStorageService(),
        credentials: appNetwork.credentials,
        devSessionToken: '',
      ),
      appNetwork.credentials,
      users: users,
    );
    await store.start();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      MyApp(
        appNetwork: appNetwork,
        sessionStore: store,
        userApi: users,
        router: createAppRouter(store),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a signed-out launch lands on the login page', (tester) async {
    await pumpApp(tester);

    expect(find.byType(LoginPage), findsOneWidget);
  });

  // Where a verified login lands is covered by test/auth/auth_redirect_test.dart:
  // the home page loads network images, which widget tests cannot fetch.
  testWidgets('logging in with an unverified email opens the verification page',
      (tester) async {
    await pumpApp(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'neo@example.test');
    await tester.enterText(find.byType(TextFormField).at(1), 'password1234');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(api.calls, ['login']);
    expect(find.byType(VerifyEmailPage), findsOneWidget);
  });

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle(); // lay out the scroll before tapping
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, String label, String text) async {
    final finder = find.widgetWithText(TextFormField, label);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.enterText(finder, text);
  }

  testWidgets('the login page links to sign-up and password reset, and back', (tester) async {
    await pumpApp(tester);

    await tapText(tester, 'Sign up');
    expect(find.byType(RegisterPage), findsOneWidget);

    await tapText(tester, 'Already have an account? Sign in');
    await tapText(tester, 'Forgot your password?');
    expect(find.byType(ForgotPasswordPage), findsOneWidget);

    await tapText(tester, 'Back to sign in');
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('signing up with profile details saves them, then asks for the code',
      (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Sign up');

    await fill(tester, 'Email', 'neo@example.test');
    await fill(tester, 'Display name', 'neo');
    await fill(tester, 'Password', 'password1234');
    await fill(tester, 'Confirm password', 'password1234');
    await fill(tester, 'First name', 'Thomas');
    await fill(tester, 'Country', 'fr');
    await tapText(tester, 'Create account');

    expect(api.calls, ['register', 'login', 'updateProfile']);
    final (publicId, profile) = users.updates.single;
    expect(publicId, 'u-1');
    expect(profile.firstName, 'Thomas');
    expect(profile.countryCode, 'FR');
    expect(find.byType(VerifyEmailPage), findsOneWidget);
  });

  testWidgets('sign-up rejects mismatched passwords without calling the server',
      (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Sign up');

    await fill(tester, 'Email', 'neo@example.test');
    await fill(tester, 'Display name', 'neo');
    await fill(tester, 'Password', 'password1234');
    await fill(tester, 'Confirm password', 'password9999');
    await tapText(tester, 'Create account');

    expect(api.calls, isEmpty);
    expect(find.text('Passwords do not match'), findsOneWidget);
  });

  testWidgets('password reset: send a code, then set a new password and get in',
      (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Forgot your password?');

    await fill(tester, 'Email', 'neo@example.test');
    await tapText(tester, 'Send code');
    await fill(tester, 'Code', '123456');
    await fill(tester, 'New password', 'new-password');
    await fill(tester, 'Confirm new password', 'new-password');
    await tapText(tester, 'Reset password');

    expect(api.calls, ['requestPasswordReset', 'resetPassword', 'login']);
    expect(find.byType(VerifyEmailPage), findsOneWidget); // the fake account is unverified
  });

  group('OAuth buttons', () {
    /// Only Google has a client ID, as if just that app were registered.
    OAuthBrowserFlow googleOnly(BrowserAuthenticate authenticate) => OAuthBrowserFlow(
          const OAuthConfig(
            clientIds: {OAuthProvider.google: 'google-id'},
            redirectUri: 'http://localhost:8081/oauth/callback',
            callbackScheme: 'musicroom',
            platformSupported: true,
          ),
          authenticate: authenticate,
        );

    Finder button(String label) => find.ancestor(
          of: find.textContaining(label),
          matching: find.byType(OutlinedButton),
        );

    testWidgets('only providers with a client ID are enabled; the others say why', (tester) async {
      store = newStore(oauth: googleOnly(({required url, required callbackUrlScheme}) async => ''));
      await store.start();
      await pumpApp(tester);

      expect(tester.widget<OutlinedButton>(button('Continue with Google')).onPressed, isNotNull);
      expect(find.text('Continue with Facebook (not configured)'), findsOneWidget);
      expect(tester.widget<OutlinedButton>(button('Continue with Facebook')).onPressed, isNull);
      expect(tester.widget<OutlinedButton>(button('Continue with 42')).onPressed, isNull);
    });

    testWidgets('Continue with Google opens the login window and signs in', (tester) async {
      Uri? opened;
      store = newStore(oauth: googleOnly(({required url, required callbackUrlScheme}) async {
        opened = Uri.parse(url);
        return 'musicroom://oauth?code=g-code&state=${opened!.queryParameters['state']}';
      }));
      await store.start();
      await pumpApp(tester);

      await tapText(tester, 'Continue with Google');

      expect(opened?.host, 'accounts.google.com');
      expect(api.lastOAuth?.code, 'g-code');
      expect(find.byType(VerifyEmailPage), findsOneWidget); // the fake account is unverified
    });

    testWidgets('closing the login window stays on the page, with no error', (tester) async {
      store = newStore(oauth: googleOnly(({required url, required callbackUrlScheme}) =>
          throw PlatformException(code: 'CANCELED')));
      await store.start();
      await pumpApp(tester);

      await tapText(tester, 'Continue with Google');

      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(api.calls, isEmpty);
    });

    testWidgets('a server refusal after the window is reported', (tester) async {
      api.failures['oauthLogin'] = const UnauthorizedError('oauth login failed');
      store = newStore(oauth: googleOnly(({required url, required callbackUrlScheme}) async =>
          'musicroom://oauth?code=x&state=${Uri.parse(url).queryParameters['state']}'));
      await store.start();
      await pumpApp(tester);

      await tapText(tester, 'Continue with Google');

      expect(find.text('Sign-in with that provider failed. Try again.'), findsOneWidget);
      expect(find.byType(LoginPage), findsOneWidget);
    });
  });
}
