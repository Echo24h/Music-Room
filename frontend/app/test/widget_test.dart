import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/models/auth/auth_user.dart';
import 'package:app/features/auth/auth_repository.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/globals/app_router.dart';
import 'package:app/main.dart';
import 'package:app/pages/home_page.dart';
import 'package:app/pages/login_page.dart';
import 'package:app/pages/verify_email_page.dart';

import 'auth/session_store_test.dart';
import 'mocks/mock_flutter_secure_storage.dart';
import 'mocks/test_http_overrides.dart';

void main() {
  late TokenStorageService storage;

  setUpAll(() {
    HttpOverrides.global = TestHttpOverrides();
  });

  tearDownAll(() {
    HttpOverrides.global = null;
  });

  setUp(() async {
    FlutterSecureStoragePlatform.instance = FakeFlutterSecureStoragePlatform();
    storage = TokenStorageService();
  });

  Future<void> pumpApp(WidgetTester tester, SessionStore store) async {
    await tester.pumpWidget(
      MyApp(sessionStore: store, router: createAppRouter(store)),
    );
    await tester.pumpAndSettle();
  }

  group('App Launch & Authentication Routing', () {
    testWidgets('launching WITHOUT session token displays LoginPage', (tester) async {
      // 1. Ensure no session is stored
      await storage.clearToken();

      final authProvider = TestAppAuthProvider(storage: storage);
      final store = SessionStore(authProvider: authProvider);
      await store.start();

      // 2. Launch the app
      await pumpApp(tester, store);

      // 3. Verify LoginPage appears and HomePage is NOT present
      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.byType(HomePage), findsNothing);
    });

    testWidgets('launching WITH valid session token displays HomePage (bypasses LoginPage)', (tester) async {
      // 1. Store a verified session token
      final session = AuthSession(
        token: 'valid-session-jwt-123',
        expiresAt: DateTime.now().add(const Duration(days: 7)),
        user: const AuthUser(
          publicId: 'user-42',
          displayName: 'MusicFan',
          email: 'fan@musicroom.test',
          emailVerified: true,
        ),
      );
      await storage.saveSession(session);

      final authProvider = TestAppAuthProvider(storage: storage);
      final store = SessionStore(authProvider: authProvider);
      await store.start();

      // 2. Launch the app
      await pumpApp(tester, store);

      // 3. Verify HomePage appears directly and LoginPage is NOT present
      expect(find.byType(HomePage), findsOneWidget);
      expect(find.byType(LoginPage), findsNothing);
    });

    testWidgets('logging out from HomePage navigates back to LoginPage', (tester) async {
      // 1. Start with an authenticated session
      final session = AuthSession(
        token: 'valid-session-jwt-123',
        expiresAt: DateTime.now().add(const Duration(days: 7)),
        user: const AuthUser(
          publicId: 'user-42',
          displayName: 'MusicFan',
          email: 'fan@musicroom.test',
          emailVerified: true,
        ),
      );
      await storage.saveSession(session);

      final authProvider = TestAppAuthProvider(storage: storage);
      final client = TestClientWrapper();
      final store = SessionStore(authProvider: authProvider, client: client);
      await store.start();

      await pumpApp(tester, store);
      expect(find.byType(HomePage), findsOneWidget);

      // 2. Trigger logout
      await store.logout();
      await tester.pumpAndSettle();

      // 3. Verify LoginPage appears after logout
      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.byType(HomePage), findsNothing);
    });

    testWidgets('logging in with an unverified email opens the verification page', (tester) async {
      await storage.clearToken();

      final authProvider = TestAppAuthProvider(storage: storage);
      final store = SessionStore(authProvider: authProvider);
      await store.start();

      await pumpApp(tester, store);

      await tester.enterText(find.byType(TextFormField).at(0), 'neo@example.test');
      await tester.enterText(find.byType(TextFormField).at(1), 'password1234');
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(authProvider.calls, ['login']);
      expect(find.byType(VerifyEmailPage), findsOneWidget);
    });
  });
}
