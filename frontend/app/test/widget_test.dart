import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chihuahua/chihuahua.dart';
import 'package:fixnum/fixnum.dart';
import 'package:hydration/hydration.dart';
import 'package:drift/native.dart';

import 'package:app/core/chihuahua/app_auth_provider.dart';
import 'package:app/core/database/database.dart' hide Playlist, Event, User;
import 'package:app/core/hydration/src/gen/screen.hydration.dart';
import 'package:app/core/models/auth/auth_user.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/main.dart';
import 'package:app/services/auth/stores/session_store.dart';
import 'package:app/services/catalog/catalog_service.dart';
import 'package:app/aggregates/playlist/domain/playlist.dart';
import 'package:app/aggregates/event/domain/event.dart';
import 'package:app/aggregates/user/domain/user.dart';
import 'package:app/aggregates/user/presentation/stores/current_user_store.dart';
import 'package:app/gen/music_room/v1/services/client_builder.dart';
import 'package:app/gen/music_room/v1/services/playlist/playlist.dart';
import 'package:app/gen/music_room/v1/services/playlist/playlist_repository.dart';
import 'package:app/gen/music_room/v1/services/event/event.dart';
import 'package:app/gen/music_room/v1/services/event/event_repository.dart';
import 'package:app/gen/chihuahua/v1/chihuahua.event.dart' as app_events;

import 'package:chihuahua/chihuahua_test.dart';
import '_fakes/fake_app_auth_provider.dart';
import '_fakes/fake_session_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppAuthProvider authProvider;
  late AppDatabase appDatabase;
  late LocalClockManager clockManager;
  late ChihuahuaClient client;
  late PlaylistRepository<PlaylistBase> playlistRepository;
  late EventRepository<EventBase> eventRepository;
  late UserRepository<UserBase> userRepository;
  late SessionStore sessionStore;
  late CurrentUserStore currentUserStore;
  late CatalogService catalogService;
  late Hydration hydration;

  setUpAll(() {
    Hydration.setRegistry(AppScreenHydrationRegistry());
    EventRegistry.registerAll(app_events.EventRegistry.factories);
  });

  setUp(() async {
    appDatabase = AppDatabase(NativeDatabase.memory());
    await appDatabase.init();

    authProvider = FakeAppAuthProvider();

    clockManager = LocalClockManager(
      clientId: 'test-client-id',
      initialClock: Int64.ZERO,
    );

    final appClient = await ChihuahuaAppClientBuilder(database: appDatabase)
        .withConfig(FakeConfig())
        .withTransport(FakeTransport())
        .withInternetProvider(FakeInternetProvider())
        .withAuthProvider(authProvider)
        .withClockManager(clockManager)
        .withClientId(clockManager.clientId)
        .withPlaylistAggregateFactory(({required snapshot, required clockManager}) =>
            Playlist.fromPersistence(snapshot: snapshot, clockManager: clockManager))
        .withEventAggregateFactory(({required snapshot, required clockManager}) =>
            Event.fromPersistence(snapshot: snapshot, clockManager: clockManager))
        .withUserAggregateFactory(({required snapshot, required clockManager}) =>
            User.fromPersistence(snapshot: snapshot, clockManager: clockManager))
        .build();

    client = appClient.client;
    playlistRepository = appClient.playlistRepository;
    eventRepository = appClient.eventRepository;
    userRepository = appClient.userRepository;

    catalogService = CatalogService(client);

    final patchClient = ChihuahuaPatchAdapter(chihuahuaClient: client);
    hydration = Hydration.configure(
      db: appDatabase,
      chihuahuaClient: client,
      patchClient: patchClient,
      middlewareUri: Uri.parse('http://127.0.0.1:8080'),
    );
    await hydration.bootstrap.initializeGate();

    sessionStore = FakeSessionStore();
    currentUserStore = CurrentUserStore(client, sessionStore);
  });

  tearDown(() async {
    currentUserStore.stop();
    sessionStore.stop();
    await appDatabase.close();
  });

  MyApp buildTestApp() {
    return MyApp(
      sessionStore: sessionStore,
      chihuahuaClient: client,
      playlistRepository: playlistRepository,
      eventRepository: eventRepository,
      userRepository: userRepository,
      appDatabase: appDatabase,
      authProvider: authProvider,
      clockManager: clockManager,
      currentUserStore: currentUserStore,
      catalogService: catalogService,
      hydration: hydration,
      router: createAppRouter(sessionStore, hydration: hydration),
    );
  }

  testWidgets('MyApp renders login page when signed out', (tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Sign in'), findsWidgets);
  });

  testWidgets('MyApp navigates to home when signed in with verified email', (tester) async {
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

    await tester.pumpWidget(buildTestApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(MyApp), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);

    // Unmount and flush Drift stream closure timer
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  });
}