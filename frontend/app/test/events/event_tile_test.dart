import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/models/event/event_summary.dart';
import 'package:app/features/event/presentation/widgets/event_tile.dart';

void main() {
  final now = DateTime(2026, 10, 15, 20);
  EventSummary live({String status = 'live', String playback = ''}) => EventSummary(
        publicId: 'e',
        name: 'E',
        status: status,
        createdAt: now,
        startsAt: DateTime(2026, 10, 15, 19),
        endsAt: DateTime(2026, 10, 15, 23),
        playback: playback,
      );

  test('a live event says until when while it plays', () {
    expect(EventTile.when(live(playback: 'playing'), now), 'Live · until 23:00');
    expect(live(playback: 'playing').isPlayingAt(now), isTrue);
  });

  test('paused as an event or as a player reads Paused, and is not playing', () {
    expect(EventTile.when(live(status: 'paused'), now), 'Paused');
    expect(EventTile.when(live(playback: 'paused'), now), 'Paused');
    expect(live(playback: 'paused').isPlayingAt(now), isFalse);
  });

  test('an event out of songs reads No music, and is not playing', () {
    expect(EventTile.when(live(playback: 'idle'), now), 'No music');
    expect(live(playback: 'idle').isPlayingAt(now), isFalse);
  });
}
