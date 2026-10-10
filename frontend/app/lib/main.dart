import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:chihuahua/chihuahua.dart';
import 'package:fixnum/fixnum.dart';
import 'package:hydration/hydration.dart';

import 'package:app/core/chihuahua/app_auth_provider.dart';
import 'package:app/core/chihuahua/app_chihuahua_config.dart';
import 'package:app/core/chihuahua/app_internet_provider.dart';
import 'package:app/core/database/database.dart';
import 'package:app/core/hydration/src/gen/screen.hydration.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/core/storage/token_storage_service.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/globals/app_constants.dart';
import 'package:app/globals/app_state.dart';
import 'package:app/services/auth/stores/session_store.dart';
import 'package:app/services/auth/widgets/oauth_browser_flow.dart';
import 'package:app/services/catalog/catalog_service.dart';
import 'package:app/aggregates/user/presentation/stores/current_user_store.dart';

Future<void> main() async {
  // 1. Required when calling async code before runApp
  WidgetsFlutterBinding.ensureInitialized();

  // Register the app-specific screen hydration registry
  Hydration.setRegistry(AppScreenHydrationRegistry());

  const host = AppConstants.backendHost;
  const port = AppConstants.backendPort;
  const secureCredentials = AppConstants.backendSecureCredentials;

  debugPrint('Connecting to backend at $host:$port (secure: $secureCredentials)');

  // 2. Initialize SQLite database, ChihuahuaClient, AuthProvider, and ClockManager
  final appDatabase = AppDatabase();
  await appDatabase.init();

  final tokenStorage = TokenStorageService();
  final authProvider = AppAuthProvider(storage: tokenStorage);
  await authProvider.init();

  final clockManager = LocalClockManager(
    clientId: authProvider.clientId ?? 'cli-${DateTime.now().microsecondsSinceEpoch.toRadixString(16)}',
    initialClock: Int64.ZERO,
  );

  final internetProvider = AppInternetProvider();
  final serverUri = AppChihuahuaConfig.resolveServerUri(
    host: host,
    port: port,
    secure: secureCredentials,
  );
  final chihuahuaConfig = AppChihuahuaConfig(
    serverUri: serverUri,
  );

  final chihuahuaClient = Client(
    config: chihuahuaConfig,
    internetProvider: internetProvider,
    authProvider: authProvider,
    storage: appDatabase,
  );
  authProvider.attachClient(chihuahuaClient);

  // Connect Chihuahua transport in the background
  try {
    await chihuahuaClient.connect();
  } catch (e) {
    debugPrint('Initial Chihuahua connection failed (will retry automatically): $e');
  }

  // 3. Initialize CatalogService
  final catalogService = CatalogService(chihuahuaClient);

  // 4. Restore the session before the router exists, so its first redirect
  //    already knows whether someone is signed in (no flash of the login page).
  final sessionStore = SessionStore(
    authProvider: authProvider,
    client: chihuahuaClient,
    storage: tokenStorage,
    oauth: OAuthBrowserFlow(OAuthConfig.fromEnvironment()),
  );
  await sessionStore.start();

  // 5. The signed-in user's profile, for the picture in every tab's top bar.
  //    Follows the session: loads on sign-in, clears on sign-out.
  final currentUserStore = CurrentUserStore(chihuahuaClient, sessionStore)..start();

  // 6. Pass instances into MyApp
  runApp(MyApp(
    sessionStore: sessionStore,
    chihuahuaClient: chihuahuaClient,
    appDatabase: appDatabase,
    authProvider: authProvider,
    clockManager: clockManager,
    currentUserStore: currentUserStore,
    catalogService: catalogService,
    router: createAppRouter(sessionStore),
  ));
}

class MyApp extends StatelessWidget {
  final SessionStore sessionStore;
  final ChihuahuaClient? chihuahuaClient;
  final AppDatabase? appDatabase;
  final AppAuthProvider? authProvider;
  final LocalClockManager? clockManager;
  final CurrentUserStore currentUserStore;
  final CatalogService catalogService;
  final GoRouter router;

  const MyApp({
    super.key,
    required this.sessionStore,
    this.chihuahuaClient,
    this.appDatabase,
    this.authProvider,
    this.clockManager,
    required this.currentUserStore,
    required this.catalogService,
    required this.router,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<SessionStore>.value(value: sessionStore),
        if (chihuahuaClient != null)
          Provider<ChihuahuaClient>.value(value: chihuahuaClient!),
        if (appDatabase != null)
          Provider<AppDatabase>.value(value: appDatabase!),
        if (authProvider != null)
          Provider<AppAuthProvider>.value(value: authProvider!),
        if (clockManager != null)
          Provider<LocalClockManager>.value(value: clockManager!),
        Provider<CurrentUserStore>.value(value: currentUserStore),
        Provider<CatalogService>.value(value: catalogService),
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
