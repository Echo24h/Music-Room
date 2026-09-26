import 'package:app/features/auth/auth_repository.dart';
import 'package:app/features/auth/data/session_repository.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:go_router/go_router.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/globals/app_state.dart';
import 'package:app/globals/app_router.dart';
import 'package:app/core/models/auth/auth_user.dart';

Future<void> main() async {
  // 1. Required when calling async code before runApp
  WidgetsFlutterBinding.ensureInitialized();

  // 2. TODO: Create and connect a ChihuahuaClient here
  //    final client = Client(
  //      config: AppChihuahuaConfig(),
  //      internetProvider: AppInternetProvider(),
  //      authProvider: AppAuthProvider(),
  //    );
  //    await client.connect();

  // 3. Restore the session before the router exists, so its first redirect
  //    already knows whether someone is signed in (no flash of the login page).
  final credentials = SessionCredentials();
  final sessionStore = SessionStore(
    SessionRepository(
      // TODO: Replace with a ChihuahuaClient-backed AuthApi implementation
      api: _StubAuthApi(),
      storage: TokenStorageService(),
      credentials: credentials,
    ),
    credentials,
  );
  await sessionStore.start();

  // 4. Pass instances into MyApp
  runApp(MyApp(
    sessionStore: sessionStore,
    router: createAppRouter(sessionStore),
  ));
}

class MyApp extends StatelessWidget {
  final SessionStore sessionStore;
  final GoRouter router;

  const MyApp({
    super.key,
    required this.sessionStore,
    required this.router,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // TODO: Provide ChihuahuaClient to the widget tree
        Provider<SessionStore>.value(value: sessionStore),

        // Later we will have to pass the State Class that can fetch friends for example.
        // For now I will just use FutureBuilder to test the frontend backend connection.
        ChangeNotifierProvider<AppState>(create: (context) => AppState()),
      ],
      builder: (context, child) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme(),
        darkTheme: AppTheme.darkTheme(),
        themeMode: ThemeMode.system,
        routerConfig: router,
      ),
    );
  }
}

/// Temporary stub until the real AuthApi is re-implemented via Chihuahua.
class _StubAuthApi implements AuthApi {
  @override
  Future<void> register(
          {required String email, required String password, required String displayName}) =>
      throw UnimplementedError('AuthApi not yet wired to Chihuahua');
  @override
  Future<AuthSession> login({required String email, required String password}) =>
      throw UnimplementedError('AuthApi not yet wired to Chihuahua');
  @override
  Future<void> logout() => throw UnimplementedError('AuthApi not yet wired to Chihuahua');
  @override
  Future<void> requestEmailVerification() =>
      throw UnimplementedError('AuthApi not yet wired to Chihuahua');
  @override
  Future<void> verifyEmail(String code) =>
      throw UnimplementedError('AuthApi not yet wired to Chihuahua');
}
