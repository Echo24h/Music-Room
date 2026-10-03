import 'package:app/core/network/app_network.dart';
import 'package:app/features/auth/auth_repository.dart';
import 'package:app/features/auth/data/auth_source.dart';
import 'package:app/features/auth/data/oauth_browser_flow.dart';
import 'package:app/features/auth/data/session_repository.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/features/user/data/user_source.dart';
import 'package:go_router/go_router.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/globals/app_state.dart';
import 'package:app/globals/app_router.dart';


Future<void> main() async {
  // 1. Required when calling async code before runApp
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Await network initialization
  final appNetwork = await AppNetwork.connect();

  final userApi = UserGrpcSource.from(appNetwork);

  // 3. Restore the session before the router exists, so its first redirect
  //    already knows whether someone is signed in (no flash of the login page).
  final sessionStore = SessionStore(
    SessionRepository(
      api: AuthGrpcSource.from(appNetwork),
      storage: TokenStorageService(),
      credentials: appNetwork.credentials,
    ),
    appNetwork.credentials,
    users: userApi,
    oauth: OAuthBrowserFlow(OAuthConfig.fromEnvironment()),
  );
  await sessionStore.start();

  // 4. Pass instances into MyApp
  runApp(MyApp(
    appNetwork: appNetwork,
    sessionStore: sessionStore,
    userApi: userApi,
    router: createAppRouter(sessionStore),
  ));
}

class MyApp extends StatelessWidget {

  final AppNetwork appNetwork;
  final SessionStore sessionStore;
  final UserApi userApi;
  final GoRouter router;

  const MyApp({
    super.key,
    required this.appNetwork,
    required this.sessionStore,
    required this.userApi,
    required this.router,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Provide AppNetwork to the rest of the widget tree
        Provider<AppNetwork>.value(value: appNetwork),
        Provider<SessionStore>.value(value: sessionStore),
        // A transport, not state: page-level stores (ProfileStore) take it.
        Provider<UserApi>.value(value: userApi),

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
