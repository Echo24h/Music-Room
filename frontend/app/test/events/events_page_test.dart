import 'package:flutter/material.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/event/event_settings.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/network/auth/session_credentials.dart';
import 'package:app/features/auth/auth_repository.dart';
import 'package:app/features/auth/data/session_repository.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/features/event/data/event_source.dart';
import 'package:app/features/event/presentation/widgets/event_tile.dart';
import 'package:app/features/user/presentation/stores/current_user_store.dart';
import 'package:app/pages/events_page.dart';

import '../auth/fake_auth_api.dart';
import '../home/fake_home_apis.dart';
import '../mocks/mock_flutter_secure_storage.dart';

// The page under a small router: /events reads the pill from the address as
// the app's route does, and an event's three screens only say where they are.
void main() {
  late FakeEventApi events;
  late SessionStore session;

  // Thursday 15 October 2026, 20:30.
  final now = DateTime(2026, 10, 15, 20, 30);
  DateTime at(int day, int hour) => DateTime(2026, 10, day, hour);

  final all = [
    event('live', startsAt: at(15, 19), endsAt: at(15, 23)),
    event('paused', status: 'paused', visibility: EventVisibility.private),
    event('later', startsAt: at(20, 18), endsAt: at(21, 2)),
    event('next', startsAt: at(16, 20), endsAt: at(16, 23)),
    event('past', startsAt: at(14, 20), endsAt: at(14, 23)),
  ];

  setUp(() async {
    FlutterSecureStoragePlatform.instance = FakeFlutterSecureStoragePlatform();
    final api = FakeAuthApi()..emailVerified = true;
    events = FakeEventApi()..events = all;
    final credentials = SessionCredentials();
    session = SessionStore(
      SessionRepository(
        api: api,
        storage: TokenStorageService(),
        credentials: credentials,
        devSessionToken: '',
      ),
      credentials,
    );
    await session.start();
    await session.login(email: 'neo@example.test', password: 'password1234');
  });

  Future<void> pumpPage(WidgetTester tester, {String location = '/events'}) async {
    Widget opened(BuildContext context, GoRouterState state) =>
        Scaffold(body: Text('opened ${state.uri.path}'));
    final router = GoRouter(initialLocation: location, routes: [
      GoRoute(
        path: '/events',
        builder: (context, state) => EventsPage(
          filter: EventFilter.fromQuery(state.uri.queryParameters['filter']),
          now: () => now,
        ),
      ),
      GoRoute(path: '/events/:id', builder: opened),
      GoRoute(path: '/events/:id/live', builder: opened),
      GoRoute(path: '/events/:id/recap', builder: opened),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<SessionStore>.value(value: session),
        Provider<CurrentUserStore>.value(value: CurrentUserStore(FakeUserApi(), session)),
        Provider<EventApi>.value(value: events),
      ],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pumpAndSettle();
  }

  Finder pill(String label) => find.widgetWithText(ChoiceChip, label);

  bool selected(WidgetTester tester, String label) =>
      tester.widget<ChoiceChip>(pill(label)).selected;

  List<String> shown(WidgetTester tester) =>
      tester.widgetList<EventTile>(find.byType(EventTile)).map((t) => t.event.publicId).toList();

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('opens on Current: what runs now, with when and who can see it', (tester) async {
    await pumpPage(tester);

    expect(selected(tester, 'Current'), isTrue);
    expect(shown(tester), ['paused', 'live']);
    expect(find.text('Event live'), findsOneWidget);
    expect(find.text('Thu 15 Oct · 19:00 – 23:00 · Public'), findsOneWidget);
    expect(find.text('No date set · Private'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget); // on the private one only
  });

  testWidgets('each pill lists its events; the loaded list is reused', (tester) async {
    await pumpPage(tester);

    await tap(tester, pill('Upcoming'));
    expect(selected(tester, 'Upcoming'), isTrue);
    expect(selected(tester, 'Current'), isFalse);
    expect(shown(tester), ['next', 'later']);
    expect(find.text('20 Oct 18:00 – 21 Oct 02:00 · Public'), findsOneWidget);

    await tap(tester, pill('Previous'));
    expect(shown(tester), ['past']);

    // Tapping the selected pill changes nothing: there is no "all".
    await tap(tester, pill('Previous'));
    expect(selected(tester, 'Previous'), isTrue);

    expect(events.calls, 1);
  });

  testWidgets('the address picks the pill', (tester) async {
    await pumpPage(tester, location: '/events?filter=previous');

    expect(selected(tester, 'Previous'), isTrue);
    expect(shown(tester), ['past']);
  });

  testWidgets('each pill says what it would hold when empty', (tester) async {
    events.events = const [];
    await pumpPage(tester);

    expect(find.text('Nothing is live right now.'), findsOneWidget);
    await tap(tester, pill('Upcoming'));
    expect(find.text('No upcoming events. Create one!'), findsOneWidget);
    await tap(tester, pill('Previous'));
    expect(find.text('Your past events show up here.'), findsOneWidget);
  });

  testWidgets('a failed load says so, and Try again recovers', (tester) async {
    events.failure = const NetworkError('offline');
    await pumpPage(tester);

    expect(find.text('Cannot reach the server. Check your connection.'), findsOneWidget);

    events.failure = null;
    await tap(tester, find.text('Try again'));
    expect(shown(tester), ['paused', 'live']);
  });

  group('tapping an event opens the screen for its phase', () {
    testWidgets('current: the live screen', (tester) async {
      await pumpPage(tester);
      await tap(tester, find.text('Event live'));
      expect(find.text('opened /events/live/live'), findsOneWidget);
    });

    testWidgets('upcoming: the info page', (tester) async {
      await pumpPage(tester, location: '/events?filter=upcoming');
      await tap(tester, find.text('Event next'));
      expect(find.text('opened /events/next'), findsOneWidget);
    });

    testWidgets('previous: the recap', (tester) async {
      await pumpPage(tester, location: '/events?filter=previous');
      await tap(tester, find.text('Event past'));
      expect(find.text('opened /events/past/recap'), findsOneWidget);
    });
  });

  group('create event', () {
    Finder createButton() => find.widgetWithText(FilledButton, 'Create event');
    Finder submit() => find.widgetWithText(FilledButton, 'Create');
    Finder nameField() => find.widgetWithText(TextFormField, 'Name');
    Finder button(String key, String label) =>
        find.descendant(of: find.byKey(Key(key)), matching: find.text(label));

    // In the picker: a leaf in the list behind it shows a day number too.
    Future<void> pickDay(WidgetTester tester, String day) async {
      Finder inPicker(String text) =>
          find.descendant(of: find.byType(DatePickerDialog), matching: find.text(text));
      await tap(tester, inPicker(day));
      await tap(tester, inPicker('OK'));
    }

    Future<void> openSheet(WidgetTester tester) async {
      await tap(tester, createButton());
      expect(find.text('New event'), findsOneWidget);
    }

    testWidgets('the button sits right below the pills', (tester) async {
      await pumpPage(tester);

      final rect = tester.getRect(createButton());
      expect(rect.top, greaterThanOrEqualTo(tester.getRect(pill('Current')).bottom));
      expect(rect.bottom, lessThanOrEqualTo(tester.getRect(find.byType(EventTile).first).top));
    });

    testWidgets('it starts at the next full hour and lasts 3 hours', (tester) async {
      await pumpPage(tester);
      await openSheet(tester);

      expect(button('starts-date', 'Thu 15 Oct 2026'), findsOneWidget);
      expect(button('starts-time', '21:00'), findsOneWidget);
      expect(button('ends-date', 'Fri 16 Oct 2026'), findsOneWidget);
      expect(button('ends-time', '00:00'), findsOneWidget);
    });

    testWidgets('a name is required', (tester) async {
      await pumpPage(tester);
      await openSheet(tester);

      await tap(tester, submit());
      expect(find.text('Give your event a name.'), findsOneWidget);
      expect(events.created, isEmpty);
    });

    testWidgets('moving the start moves the end; an end before the start is refused',
        (tester) async {
      await pumpPage(tester);
      await openSheet(tester);
      await tester.enterText(nameField(), 'Rooftop');

      // The start to the 17th: the end follows, still 3 hours later.
      await tap(tester, find.byKey(const Key('starts-date')));
      await pickDay(tester, '17');
      expect(button('starts-date', 'Sat 17 Oct 2026'), findsOneWidget);
      expect(button('ends-date', 'Sun 18 Oct 2026'), findsOneWidget);

      // The end back to the 15th, before the start.
      await tap(tester, find.byKey(const Key('ends-date')));
      await pickDay(tester, '15');
      await tap(tester, submit());

      expect(find.text('The event must end after it starts.'), findsOneWidget);
      expect(events.created, isEmpty);
    });

    testWidgets('creating sends the choices, opens the event, and lists it', (tester) async {
      await pumpPage(tester);
      await openSheet(tester);

      await tester.enterText(nameField(), '  Rooftop ');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Description (optional)'), 'Bring snacks');
      await tap(tester, find.text('Private'));
      expect(find.text(EventVisibility.private.description), findsOneWidget);
      await tap(tester, find.text('Only people I invite'));
      await tap(tester, submit());

      expect(events.created.single, (
        host: 'u-1',
        name: 'Rooftop',
        description: 'Bring snacks',
        visibility: EventVisibility.private,
        voteLicense: VoteLicense.invitedOnly,
        startsAt: at(15, 21),
        endsAt: at(16, 0),
      ));
      // It starts in half an hour: its info page.
      expect(find.text('opened /events/new-1'), findsOneWidget);

      GoRouter.of(tester.element(find.text('opened /events/new-1'))).pop();
      await tester.pumpAndSettle();
      await tap(tester, pill('Upcoming'));
      expect(shown(tester), ['new-1', 'next', 'later']);
      expect(find.text('15 Oct 21:00 – 16 Oct 00:00 · Private'), findsOneWidget);
    });

    testWidgets('a refusal keeps the form open with the message and what was typed',
        (tester) async {
      await pumpPage(tester);
      await openSheet(tester);
      events.failure = const NetworkError('offline');

      await tester.enterText(nameField(), 'Rooftop');
      await tap(tester, submit());

      expect(find.text('New event'), findsOneWidget);
      expect(find.text('Cannot reach the server. Check your connection.'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Rooftop'), findsOneWidget);
    });
  });
}
