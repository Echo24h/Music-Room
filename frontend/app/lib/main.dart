import 'package:app/core/network/app_network.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/globals/app_state.dart';
import 'package:app/globals/app_router.dart';


late final SharedPreferences sharedPrefs;


// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   sharedPrefs = await SharedPreferences.getInstance();

//   runApp(const MyApp());
// }

Future<void> main() async {
  // 1. Required when calling async code before runApp
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Await network initialization
  final appNetwork = await AppNetwork.connect();

  // 3. Pass instance into MyApp
  runApp(MyApp(appNetwork: appNetwork));
}

class MyApp extends StatelessWidget {

  final AppNetwork appNetwork;

  const MyApp({super.key, required this.appNetwork});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Provide AppNetwork to the rest of the widget tree
        Provider<AppNetwork>.value(value: appNetwork),

        // Later we will have to pass the State Class that can fetch friends for example.
        // For now I will just use FutureBuilder to test the frontend backend connection.
        ChangeNotifierProvider<AppState>(create: (context) => AppState()),
      ],
      builder: (context, child) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme(),
        darkTheme: AppTheme.darkTheme(),
        themeMode: ThemeMode.system,
        routerConfig: appRouter,
      ),
    );
  }
}
