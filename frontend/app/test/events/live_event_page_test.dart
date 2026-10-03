import 'package:flutter/material.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/network/auth/session_credentials.dart';
import 'package:app/features/auth/auth_repository.dart';
import 'package:app/features/auth/data/session_repository.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/features/event/data/event_source.dart';
import 'package:app/pages/live_event_page.dart';

import '../auth/fake_auth_api.dart';
import '../mocks/mock_flutter_secure_storage.dart';
import 'fake_live_event_api.dart';

void main() {
  late FakeLiveEventApi api;
  late SessionStore session;

  final updatedAt = DateTime(2026, 10, 3, 21);
  // Five seconds after the server's last answer; a test may move it.
  late DateTime now;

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

    now = updatedAt.add(const Duration(seconds: 5));
    api = FakeLiveEventApi()
      ..current = EventPlayback(
        currentEntryId: 1,
        track: track('Midnight City'),
        isPaused: false,
        position: const Duration(seconds: 10),
        updatedAt: updatedAt,
      )
      ..queued = [entry('q1', votes: 4)];
  });

  // pump, not pumpAndSettle: the progress bar repaints on a timer while the
  // song plays, so the tree never settles.
  Future<void> pumpPage(
    WidgetTester tester, {
    Duration pollEvery = const Duration(minutes: 10),
  }) async {
    // A phone-height screen: the default 800x600 puts the controls and the
    // queue below the fold, where the list does not build them.
    tester.view
      ..physicalSize = const Size(800, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<SessionStore>.value(value: session),
        Provider<LiveEventApi>.value(value: api),
      ],
      child: MaterialApp(
        home: LiveEventPage(
          publicId: 'e1',
          now: () => now,
          audio: () => FakeAudioOutput(),
          pollEvery: pollEvery,
        ),
      ),
    ));
    await tester.pump();
    await tester.pump();
  }

  /// The ballot button of the row showing [title].
  Finder ballotOf(String title) => find.descendant(
        of: find.ancestor(of: find.text(title), matching: find.byType(ListTile)),
        matching: find.byType(IconButton),
      );

  testWidgets('a member sees the vote page, without the player', (tester) async {
    api.queued = [entry('q1', votes: 4), entry('q2', votes: 1)];
    await pumpPage(tester);

    expect(find.text('Event e1'), findsOneWidget);
    expect(find.text('Player'), findsNothing);
    expect(find.byTooltip('Pause'), findsNothing);

    // The banner: what plays, and where, read-only.
    expect(find.text('NOW PLAYING'), findsOneWidget);
    expect(find.text('Midnight City'), findsOneWidget);
    expect(find.text('0:15'), findsOneWidget); // 10 s + the 5 since the server's answer
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byType(Slider), findsNothing);

    // The songs, each with its votes and a ballot button that says nothing.
    expect(find.text('Song q1'), findsOneWidget);
    expect(find.text('Artist of Song q1'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.byIcon(Icons.how_to_vote_outlined), findsNWidgets(2));
    expect(find.textContaining('Vote'), findsNothing);
  });

  testWidgets("the banner's bar follows the song; with nothing playing it says so", (tester) async {
    await pumpPage(tester);
    expect(find.text('0:15'), findsOneWidget);

    now = now.add(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('0:18'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
    expect(bar.value, closeTo(18 / 30, 0.001));

    // The song ended and nothing was queued.
    await tester.pumpWidget(const SizedBox());
    api.current = EventPlayback.idle(updatedAt);
    await pumpPage(tester);
    expect(find.text('Nothing is playing yet'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('a vote counts once, moves the song up, and fills the ballot', (tester) async {
    api.queued = [entry('q1', votes: 2), entry('q2', votes: 2)];
    await pumpPage(tester);
    expect(
      tester.getTopLeft(find.text('Song q1')).dy,
      lessThan(tester.getTopLeft(find.text('Song q2')).dy),
    );

    await tester.tap(ballotOf('Song q2'));
    await tester.pump();
    await tester.pump();

    expect(api.votes, ['q2']);
    expect(find.text('3'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Song q2')).dy,
      lessThan(tester.getTopLeft(find.text('Song q1')).dy),
      reason: 'the most-voted song comes first',
    );
    expect(find.byIcon(Icons.how_to_vote), findsOneWidget);
    expect(tester.widget<IconButton>(ballotOf('Song q2')).onPressed, isNull,
        reason: 'there is no un-vote');

    await tester.tap(ballotOf('Song q2'));
    await tester.pump();
    expect(api.votes, ['q2']);
  });

  testWidgets('a song already voted for comes filled and disabled', (tester) async {
    api.queued = [entry('q1', votes: 1, voted: true)];
    await pumpPage(tester);

    expect(find.byIcon(Icons.how_to_vote), findsOneWidget);
    expect(tester.widget<IconButton>(ballotOf('Song q1')).onPressed, isNull);
  });

  testWidgets('a refused vote says why', (tester) async {
    api.voteFailure = const UnauthorizedError('outside the vote window');
    await pumpPage(tester);

    await tester.tap(ballotOf('Song q1'));
    await tester.pump();
    await tester.pump();
    expect(find.text("You can't vote in this event."), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('a vote for a song that started playing says so', (tester) async {
    await pumpPage(tester);

    // Meanwhile it was played.
    api.queued = [];
    await tester.tap(ballotOf('Song q1'));
    await tester.pump();
    await tester.pump();

    expect(find.text('That song has already left the queue.'), findsOneWidget);
    expect(find.text('Song q1'), findsNothing);
  });

  testWidgets('the search filters the queue by title or artist', (tester) async {
    api.queued = [
      entry('q1', artist: 'Daft Punk'),
      entry('q2', artist: 'M83'),
      entry('q3', artist: 'Justice'),
    ];
    await pumpPage(tester);

    await tester.enterText(find.byType(TextField), 'daft');
    await tester.pump();
    expect(find.text('Song q1'), findsOneWidget);
    expect(find.text('Song q2'), findsNothing);

    await tester.enterText(find.byType(TextField), 'song q3');
    await tester.pump();
    expect(find.text('Song q3'), findsOneWidget);
    expect(find.text('Song q1'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('No song matches "zzz".'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(find.text('Song q1'), findsOneWidget);
    expect(find.text('Song q2'), findsOneWidget);
    expect(find.text('Song q3'), findsOneWidget);
    expect(api.queueReads, 1, reason: 'searching sends nothing');
  });

  testWidgets('the search scrolls away, and comes back on scrolling up', (tester) async {
    // Paused, so the bar does not tick and the tree can settle.
    api
      ..current = EventPlayback(
        currentEntryId: 1,
        track: track('Midnight City'),
        isPaused: true,
        position: const Duration(seconds: 10),
        updatedAt: updatedAt,
      )
      ..queued = [for (var i = 0; i < 40; i++) entry('q$i')];
    await pumpPage(tester);
    final search = find.byType(TextField).hitTestable();
    expect(search, findsOneWidget);

    await tester.drag(find.text('Song q3'), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(search, findsNothing);
    expect(find.text('NOW PLAYING'), findsOneWidget, reason: 'the banner stays');

    await tester.drag(find.text('Song q12'), const Offset(0, 80));
    await tester.pumpAndSettle();
    expect(search, findsOneWidget);
    expect(find.text('Song q0'), findsNothing, reason: 'still mid-list');
  });

  testWidgets("the queue is read again while open: others' votes show up", (tester) async {
    await pumpPage(tester, pollEvery: const Duration(seconds: 5));
    expect(find.text('4'), findsOneWidget);

    api.queued = [entry('q1', votes: 9)];
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.text('9'), findsOneWidget);

    // Closed: no more reads.
    await tester.pumpWidget(const SizedBox());
    final reads = api.queueReads;
    await tester.pump(const Duration(seconds: 20));
    expect(api.queueReads, reads);
  });

  testWidgets('the person in control gets the player, and can switch to the vote page',
      (tester) async {
    api.canControl = true;
    await pumpPage(tester);

    expect(find.text('Midnight City'), findsOneWidget);
    expect(find.text('0:15'), findsOneWidget); // 10 s + the 5 since the server's answer
    expect(find.text('Up next'), findsOneWidget);
    expect(find.text('Song q1'), findsOneWidget);

    await tester.tap(find.text('Vote'));
    await tester.pump();
    expect(find.text('NOW PLAYING'), findsOneWidget);
    expect(find.byTooltip('Pause'), findsNothing);
    expect(ballotOf('Song q1'), findsOneWidget);
  });

  testWidgets('pause sends the live position', (tester) async {
    api.canControl = true;
    await pumpPage(tester);

    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    await tester.pump();

    expect(api.sent.single, (isPaused: true, position: const Duration(seconds: 15)));
    expect(find.byTooltip('Play'), findsOneWidget);
  });
}
