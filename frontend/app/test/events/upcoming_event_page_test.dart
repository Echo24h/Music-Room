import 'package:flutter/material.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:app/core/models/event/event_details.dart';
import 'package:app/core/network/auth/session_credentials.dart';
import 'package:app/features/auth/auth_repository.dart';
import 'package:app/features/auth/data/session_repository.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/features/event/data/event_source.dart';
import 'package:app/pages/upcoming_event_page.dart';

import '../auth/fake_auth_api.dart';
import '../home/fake_home_apis.dart' as home;
import '../mocks/mock_flutter_secure_storage.dart';
import 'fake_event_info_api.dart';
import 'fake_live_event_api.dart';

void main() {
  late FakeEventInfoApi api;
  late SessionStore session;

  final now = DateTime(2026, 10, 3, 20);

  setUp(() async {
    FlutterSecureStoragePlatform.instance = FakeFlutterSecureStoragePlatform();
    final auth = FakeAuthApi()..emailVerified = true;
    final credentials = SessionCredentials();
    session = SessionStore(
      SessionRepository(
        api: auth,
        storage: TokenStorageService(),
        credentials: credentials,
        devSessionToken: '',
      ),
      credentials,
    );
    await session.start();
    await session.login(email: 'neo@example.test', password: 'password1234');

    final starts = now.add(const Duration(days: 2, hours: 4, minutes: 10));
    api = FakeEventInfoApi()
      ..eventSummary =
          home.event('e1', startsAt: starts, endsAt: starts.add(const Duration(hours: 3)))
      ..guestList = const [
        EventMember(displayName: 'Morpheus', role: 'owner', publicId: 'u-morpheus'),
        EventMember(displayName: 'Neo', role: 'viewer', publicId: 'u-neo'),
        EventMember(displayName: 'Trinity', role: 'viewer', publicId: 'u-trinity'),
      ]
      ..queued = [entry('q1', votes: 3), entry('q2', votes: 1)];
  });

  // The page under a small router, so "Join now" has somewhere to go.
  Future<void> pumpPage(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/events/e1',
      routes: [
        GoRoute(
          path: '/events/:id',
          builder: (context, state) =>
              UpcomingEventPage(publicId: state.pathParameters['id']!, now: () => now),
        ),
        GoRoute(
          path: '/events/:id/live',
          builder: (context, state) => Text('live ${state.pathParameters['id']}'),
        ),
        GoRoute(
          path: '/users/:id',
          builder: (context, state) => Text('profile ${state.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<SessionStore>.value(value: session),
        Provider<EventInfoApi>.value(value: api),
      ],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('shows when it starts, who is coming and what is lined up', (tester) async {
    await pumpPage(tester);

    expect(find.text('Event e1'), findsWidgets); // app bar and header
    expect(find.text('Starts in 2 d 4 h'), findsOneWidget);
    expect(find.text('people invited'), findsOneWidget);
    expect(find.text('songs lined up'), findsOneWidget);
    expect(find.text('4'), findsOneWidget); // votes so far: 3 + 1
    expect(find.text('Morpheus'), findsOneWidget);
    expect(find.text('Neo, Trinity'), findsOneWidget);
    expect(find.text('Song q1'), findsOneWidget);
    expect(find.text('Song q2'), findsOneWidget);
    expect(find.text('Join now'), findsNothing);
  });

  testWidgets('an empty event says so', (tester) async {
    api
      ..guestList = const [EventMember(displayName: 'Morpheus', role: 'owner')]
      ..queued = const [];
    await pumpPage(tester);

    expect(find.text('No one invited yet. It is public: anyone can join in.'), findsOneWidget);
    expect(find.text('No songs lined up yet.'), findsOneWidget);
  });

  testWidgets('once it has started, it offers the live screen', (tester) async {
    api.eventSummary = home.event('e1', status: 'live');
    await pumpPage(tester);

    await tester.tap(find.text('Join now'));
    await tester.pumpAndSettle();
    expect(find.text('live e1'), findsOneWidget);
  });

  testWidgets('the host and each guest open their profile', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.text('Morpheus'));
    await tester.pumpAndSettle();
    expect(find.text('profile u-morpheus'), findsOneWidget);

    await pumpPage(tester);
    await tester.tap(find.byTooltip('Trinity'));
    await tester.pumpAndSettle();
    expect(find.text('profile u-trinity'), findsOneWidget);
  });
}
