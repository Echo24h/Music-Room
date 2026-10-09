import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:grpc/grpc.dart' hide Client;

import 'package:app/core/chihuahua/app_auth_provider.dart';
import 'package:app/core/chihuahua/app_chihuahua_config.dart';
import 'package:app/core/chihuahua/app_internet_provider.dart';
import 'package:app/core/hydration/src/gen/screen.hydration.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/features/auth/auth_repository.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/gen/music_room/v1/services/auth_service.pbgrpc.dart';
import 'package:app/globals/app_constants.dart';
import 'package:app/globals/app_router.dart';
import 'package:app/globals/app_state.dart';
import 'package:chihuahua/chihuahua.dart';
import 'package:hydration/hydration.dart';

Future<void> main() async {
  // 1. Required when calling async code before runApp
  WidgetsFlutterBinding.ensureInitialized();

  // Register the app-specific screen hydration registry
  Hydration.setRegistry(AppScreenHydrationRegistry());

  const host = AppConstants.backendHost;
  const port = AppConstants.backendPort;
  const secureCredentials = AppConstants.backendSecureCredentials;

  debugPrint('Connecting to backend at $host:$port (secure: $secureCredentials)');

  // 2. Initialize ChihuahuaClient and AuthProvider
  final tokenStorage = TokenStorageService();
  final authProvider = AppAuthProvider(storage: tokenStorage);
  await authProvider.init();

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
  );
  authProvider.attachClient(chihuahuaClient);

  // 3. Optional AuthService for email verification on native platforms
  AuthServiceClient? authService;
  if (!kIsWeb) {
    final options = ChannelOptions(
      credentials: secureCredentials ? const ChannelCredentials.secure() : const ChannelCredentials.insecure(),
    );
    final channel = ClientChannel(host, port: port, options: options);
    authService = AuthServiceClient(channel);
  }

  final sessionStore = SessionStore(
    authProvider: authProvider,
    client: chihuahuaClient,
    authServiceClient: authService,
  );
  await sessionStore.start();

  // Connect Chihuahua transport in the background
  try {
    await chihuahuaClient.connect();
  } catch (e) {
    debugPrint('Initial Chihuahua connection failed (will retry automatically): $e');
  }

  // 4. Pass instances into MyApp
  runApp(MyApp(
    sessionStore: sessionStore,
    chihuahuaClient: chihuahuaClient,
    router: createAppRouter(sessionStore),
  ));
}

class MyApp extends StatelessWidget {
  final SessionStore sessionStore;
  final ChihuahuaClient? chihuahuaClient;
  final GoRouter router;

  const MyApp({
    super.key,
    required this.sessionStore,
    this.chihuahuaClient,
    required this.router,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<SessionStore>.value(value: sessionStore),
        if (chihuahuaClient != null)
          Provider<ChihuahuaClient>.value(value: chihuahuaClient!),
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
