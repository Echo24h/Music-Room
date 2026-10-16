import 'package:flutter/material.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/event/event_details.dart';
import 'package:app/core/models/event/event_settings.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/models/user/friend_summary.dart';
import 'package:app/core/network/auth/session_credentials.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/features/auth/auth_repository.dart';
import 'package:app/features/auth/data/session_repository.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/features/event/data/event_source.dart';
import 'package:app/features/user/data/user_source.dart';
import 'package:app/pages/event_settings_page.dart';

import '../auth/fake_auth_api.dart';
import '../home/fake_home_apis.dart' as home;
import '../mocks/mock_flutter_secure_storage.dart';
import '../user/fake_social_api.dart';
import 'fake_event_settings_api.dart';

void main() {
  late FakeEventSettingsApi api;
  late FakeSocialApi social;
  late SessionStore session;

  // The signed-in user is u-1 (FakeAuthApi). The host is the owner.
  EventMember member(String id, String role) =>
      EventMember(displayName: 'Name $id', role: role, publicId: id);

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
    api = FakeEventSettingsApi(home.event('e1'));
    social = FakeSocialApi();
  });

  Future<void> pumpPage(WidgetTester tester, List<EventMember> people) async {
    api.people = people;
    tester.view
      ..physicalSize = const Size(412, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/events/e1/settings',
      routes: [
        GoRoute(
          path: '/events/:id/settings',
          builder: (context, state) => EventSettingsPage(publicId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/users/:id',
          builder: (context, state) => Text('profile ${state.pathParameters['id']}'),
        ),
        GoRoute(path: '/events', builder: (context, state) => const Text('events list')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<SessionStore>.value(value: session),
        Provider<EventInfoApi>.value(value: api),
        Provider<EventSettingsApi>.value(value: api),
        Provider<SocialApi>.value(value: social),
      ],
      child: MaterialApp.router(theme: AppTheme.lightTheme(), routerConfig: router),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('shows who can find it, who can vote, and the host and invited people',
      (tester) async {
    await pumpPage(tester, [member('u-1', 'owner'), member('u-2', 'viewer')]);

    expect(find.text('Event e1'), findsOneWidget);
    expect(find.text(EventVisibility.public.description), findsOneWidget);
    expect(find.text(VoteLicense.everyone.description), findsOneWidget);
    expect(find.text('Invited people (2)'), findsOneWidget);
    expect(find.text('Host'), findsOneWidget);
    expect(find.text('Invited'), findsOneWidget);
  });

  testWidgets('the host makes it private and votes invited-only', (tester) async {
    await pumpPage(tester, [member('u-1', 'owner')]);

    await tester.tap(find.text('Private'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(VoteLicense.invitedOnly.label));
    await tester.pumpAndSettle();

    expect(api.calls, ['visibility private', 'license invited_only']);
    expect(find.text(EventVisibility.private.description), findsOneWidget);
    expect(find.text(VoteLicense.invitedOnly.description), findsOneWidget);
  });

  testWidgets('a place-and-time licence is shown, and can be left for another', (tester) async {
    api.eventSummary = EventSummary(
      publicId: 'e1',
      name: 'Event e1',
      status: 'scheduled',
      createdAt: home.epoch,
      voteLicense: 'location_time',
    );
    await pumpPage(tester, [member('u-1', 'owner')]);
    expect(find.textContaining('Only people at the venue'), findsOneWidget);

    await tester.tap(find.text(VoteLicense.everyone.label));
    await tester.pumpAndSettle();

    expect(api.calls, ['license everyone']);
  });

  testWidgets('an invited person sees everything but changes nothing', (tester) async {
    await pumpPage(tester, [member('u-9', 'owner'), member('u-1', 'viewer')]);

    await tester.tap(find.text('Private'));
    await tester.pumpAndSettle();

    expect(api.calls, isEmpty);
    expect(find.text('Only its host and admins can change these.'), findsOneWidget);
    expect(find.text('Invite'), findsNothing);
    expect(find.text('Delete event'), findsNothing);
  });

  testWidgets('invite lists the friends not in it yet, and adds the one picked', (tester) async {
    social.friendList = const [
      FriendSummary(publicId: 'u-2', displayName: 'Already in'),
      FriendSummary(publicId: 'u-3', displayName: 'Trinity'),
    ];
    await pumpPage(tester, [member('u-1', 'owner'), member('u-2', 'viewer')]);

    await tester.tap(find.text('Invite'));
    await tester.pumpAndSettle();
    expect(find.text('Already in'), findsNothing);
    await tester.tap(find.text('Trinity'));
    await tester.pumpAndSettle();

    expect(api.calls, ['invite u-3']);
    expect(find.text('Invited people (3)'), findsOneWidget);
  });

  testWidgets('a refused change says why', (tester) async {
    await pumpPage(tester, [member('u-1', 'owner')]);
    api.failure = const UnauthorizedError('permission denied');

    await tester.tap(find.text('Private'));
    await tester.pumpAndSettle();

    expect(find.text("You can't change this event."), findsOneWidget);
  });

  testWidgets('the host deletes it after saying yes', (tester) async {
    await pumpPage(tester, [member('u-1', 'owner')]);

    await tester.tap(find.text('Delete event'));
    await tester.pumpAndSettle();
    expect(api.deleted, isFalse, reason: 'asks first');
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(api.deleted, isTrue);
    expect(find.text('events list'), findsOneWidget);
  });

  testWidgets('an invited person opens their profile', (tester) async {
    await pumpPage(tester, [member('u-1', 'owner'), member('u-2', 'viewer')]);

    await tester.tap(find.text('Name u-2'));
    await tester.pumpAndSettle();

    expect(find.text('profile u-2'), findsOneWidget);
  });
}
