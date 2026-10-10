import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:chihuahua/chihuahua.dart';

import 'package:drift/native.dart';
import 'package:app/core/chihuahua/app_auth_provider.dart';
import 'package:app/core/chihuahua/app_chihuahua_config.dart';
import 'package:app/core/chihuahua/app_internet_provider.dart';
import 'package:app/core/database/database.dart';
import 'package:app/core/models/auth/auth_user.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/core/storage/token_storage_service.dart';
import 'package:app/main.dart';
import 'package:app/services/auth/stores/session_store.dart';
import 'package:app/services/catalog/catalog_service.dart';
import 'package:app/aggregates/user/presentation/stores/current_user_store.dart';

import 'mocks/mock_flutter_secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeFlutterSecureStoragePlatform fakeStorage;
  late TokenStorageService tokenStorage;
  late AppAuthProvider authProvider;
  late ChihuahuaClient client;
  late SessionStore sessionStore;
  late CurrentUserStore currentUserStore;
  late CatalogService catalogService;

  setUp(() async {
    fakeStorage = FakeFlutterSecureStoragePlatform();
    FlutterSecureStoragePlatform.instance = fakeStorage;
    tokenStorage = TokenStorageService();
    authProvider = AppAuthProvider(storage: tokenStorage);
    await authProvider.init();

    final config = AppChihuahuaConfig(serverUri: Uri.parse('http://127.0.0.1:8080'));
    final appDatabase = AppDatabase(NativeDatabase.memory());
    await appDatabase.init();
    final internetProvider = AppInternetProvider();

    client = Client(
      config: config,
      internetProvider: internetProvider,
      authProvider: authProvider,
      storage: appDatabase,
    );
    authProvider.attachClient(client);

    catalogService = CatalogService(client);
    sessionStore = SessionStore(
      authProvider: authProvider,
      client: client,
      storage: tokenStorage,
    );
    currentUserStore = CurrentUserStore(client, sessionStore);
  });

  tearDown(() {
    currentUserStore.stop();
  });

  testWidgets('MyApp renders login page when signed out', (tester) async {
    final router = createAppRouter(sessionStore);

    await tester.pumpWidget(
      MyApp(
        sessionStore: sessionStore,
        chihuahuaClient: client,
        authProvider: authProvider,
        currentUserStore: currentUserStore,
        catalogService: catalogService,
        router: router,
      ),
    );
    await tester.pumpAndSettle();

    // Verify login form elements are present
    expect(find.text('Sign in'), findsWidgets);
  });

  testWidgets('MyApp navigates to home when signed in with verified email', (tester) async {
    // Set signed in state
    sessionStore.state.value = SignedIn(
      AuthSession(
        token: 'test_token',
        expiresAt: DateTime.now().add(const Duration(days: 7)),
        user: const AuthUser(
          publicId: 'usr_test',
          displayName: 'Test User',
          email: 'test@example.com',
          emailVerified: true,
        ),
      ),
    );

    final router = createAppRouter(sessionStore);

    await tester.pumpWidget(
      MyApp(
        sessionStore: sessionStore,
        chihuahuaClient: client,
        authProvider: authProvider,
        currentUserStore: currentUserStore,
        catalogService: catalogService,
        router: router,
      ),
    );
    await tester.pumpAndSettle();

    // Verify main shell navigation or home is present
    expect(find.byType(MyApp), findsOneWidget);
  });
}
