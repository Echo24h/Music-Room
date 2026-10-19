import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/models/event/event_settings.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/features/event/presentation/widgets/event_voting_section.dart';
import 'fake_live_event_api.dart' show FakePositionSource;

void main() {
  final now = DateTime(2026, 10, 19, 12);
  final event = EventSummary(
    publicId: 'e-1',
    name: 'Test Event',
    status: 'active',
    createdAt: now,
    startsAt: now,
    endsAt: now.add(const Duration(hours: 3)),
  );

  testWidgets('EventVotingSection renders voting choices and invokes onVoteChanged',
      (tester) async {
    VoteChoice? selected;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(),
        home: Scaffold(
          body: EventVotingSection(
            event: event,
            vote: VoteChoice.everyone,
            venue: null,
            window: const Object(),
            canManage: true,
            enabled: true,
            busy: false,
            placing: false,
            draft: null,
            positions: FakePositionSource(),
            showMap: false,
            onVoteChanged: (choice) => selected = choice,
            onDraftChanged: (_) {},
            onSavePlace: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Who can vote'), findsOneWidget);
    expect(find.text('Everyone'), findsOneWidget);
    expect(find.text('Invited'), findsOneWidget);
    expect(find.text('Place & time'), findsOneWidget);

    await tester.tap(find.text('Invited'));
    await tester.pumpAndSettle();

    expect(selected, equals(VoteChoice.invited));
  });
}
