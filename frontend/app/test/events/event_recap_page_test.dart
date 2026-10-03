import 'package:flutter/material.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/event/event_details.dart';
import 'package:app/core/network/auth/session_credentials.dart';
import 'package:app/features/auth/auth_repository.dart';
import 'package:app/features/auth/data/session_repository.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/features/event/data/event_source.dart';
import 'package:app/pages/event_recap_page.dart';

import '../auth/fake_auth_api.dart';
import '../home/fake_home_apis.dart' as home;
import '../mocks/mock_flutter_secure_storage.dart';
import 'fake_event_info_api.dart';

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

    api = FakeEventInfoApi()
      ..eventSummary = home.event('e1', status: 'ended')
      ..eventRecap = EventRecap(
        played: [
          played('Midnight City', votes: 4, by: 'Neo'),
          played('Intro', votes: 1, by: 'Neo'),
          played('Skipped one', by: 'Trinity', skipped: true),
        ],
        votesCast: 5,
        songsSuggested: 6,
        participants: 3,
        members: 2,
      );
  });

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<SessionStore>.value(value: session),
        Provider<EventInfoApi>.value(value: api),
      ],
      child: MaterialApp(home: EventRecapPage(publicId: 'e1', now: () => now)),
    ));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('shows the numbers, the highlights and every song, in order', (tester) async {
    await pumpPage(tester);

    expect(find.text('Ended'), findsOneWidget);
    expect(find.text('songs played'), findsOneWidget); // 2: the skipped one does not count
    expect(find.text('1 min'), findsOneWidget); // two 30-second previews
    expect(find.text('votes cast'), findsOneWidget);
    expect(find.text('people took part'), findsOneWidget);
    expect(find.text('6 songs suggested, 2 people on the guest list.'), findsOneWidget);

    expect(find.text('Most voted'), findsOneWidget);
    expect(find.text('Midnight City · Artist of Midnight City'), findsOneWidget);
    expect(find.text('Top suggester'), findsOneWidget);
    expect(find.text('2 songs played'), findsOneWidget);

    final titles = ['Midnight City', 'Intro', 'Skipped one'];
    final ys = [for (final t in titles) tester.getTopLeft(find.text(t).last).dy];
    expect(ys, orderedEquals([...ys]..sort()));
    expect(find.textContaining('skipped'), findsOneWidget);
  });

  testWidgets('an event that played nothing says so', (tester) async {
    api.eventRecap = const EventRecap(members: 1);
    await pumpPage(tester);

    expect(find.text('No music was played at this event.'), findsOneWidget);
    expect(find.text('Most voted'), findsNothing);
  });

  testWidgets('a recap that fails to load keeps the event and says so', (tester) async {
    api.recapFailure = const NetworkError('offline');
    await pumpPage(tester);

    expect(find.text('Event e1'), findsWidgets);
    expect(find.text('The recap could not be loaded. Pull to retry.'), findsOneWidget);
  });
}
