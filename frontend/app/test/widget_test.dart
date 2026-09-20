import 'package:flutter/material.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/network/app_network.dart';
import 'package:app/features/auth/auth_repository.dart';
import 'package:app/features/auth/data/session_repository.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/globals/app_router.dart';
import 'package:app/main.dart';
import 'package:app/pages/login_page.dart';
import 'package:app/pages/verify_email_page.dart';

import 'auth/fake_auth_api.dart';
import 'mocks/mock_flutter_secure_storage.dart';

void main() {
  late FakeAuthApi api;
  late AppNetwork appNetwork;
  late SessionStore store;

  setUp(() async {
    FlutterSecureStoragePlatform.instance = FakeFlutterSecureStoragePlatform();
    api = FakeAuthApi();
    appNetwork = await AppNetwork.connect();
    store = SessionStore(
      SessionRepository(
        api: api,
        storage: TokenStorageService(),
        credentials: appNetwork.credentials,
        devSessionToken: '',
      ),
      appNetwork.credentials,
    );
    await store.start();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      MyApp(appNetwork: appNetwork, sessionStore: store, router: createAppRouter(store)),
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
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(api.calls, ['login']);
    expect(find.byType(VerifyEmailPage), findsOneWidget);
  });
}
