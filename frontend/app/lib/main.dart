import 'package:app/features/auth/auth_repository.dart';
import 'package:app/features/auth/data/session_repository.dart';
import 'package:app/features/auth/network/auth_grpc_source.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/gen/music_room/v1/services/auth_service.pbgrpc.dart';
import 'package:app/globals/app_constants.dart';
import 'package:go_router/go_router.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/globals/app_state.dart';
import 'package:app/globals/app_router.dart';

import 'package:app/features/auth/network/auth_interceptor.dart';
import 'package:grpc/grpc.dart';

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

  const host = AppConstants.backendHost;
  const port = AppConstants.backendPort;
  const secureCredentials = AppConstants.backendSecureCredentials;

  debugPrint('Try to connect to $host:$port');

  const options = ChannelOptions(
    credentials: secureCredentials ? ChannelCredentials.secure() : ChannelCredentials.insecure(),
  );

  final channel = ClientChannel(host, port: port, options: options);

  final authService = AuthServiceClient(
    channel,
    interceptors: [AuthInterceptor(credentials)],
  );
  final sessionStore = SessionStore(
    SessionRepository(
      // TODO: Replace with a ChihuahuaClient-backed AuthApi & AuthProvider implementation
      api: AuthGrpcSource(authService),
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
