import 'package:flutter/material.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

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
  final now = updatedAt.add(const Duration(seconds: 5));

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
  Future<void> pumpPage(WidgetTester tester) async {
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
        home: LiveEventPage(publicId: 'e1', now: () => now, audio: () => FakeAudioOutput()),
      ),
    ));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('a member sees the vote page, without the player', (tester) async {
    await pumpPage(tester);

    expect(find.text('Event e1'), findsOneWidget);
    expect(find.text('Vote for the next song'), findsOneWidget);
    expect(find.text('Player'), findsNothing);
    expect(find.text('Midnight City'), findsNothing);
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
    expect(find.text('Vote for the next song'), findsOneWidget);
    expect(find.text('Midnight City'), findsNothing);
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
