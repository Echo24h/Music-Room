import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/models/event/event_details.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/aggregates/event/presentation/widgets/event_info.dart';

EventTrack track(String title) =>
    EventTrack(title: title, artist: 'artist', duration: const Duration(seconds: 30));

PlayedSong played(String title, {int votes = 0, String? by, bool skipped = false}) =>
    PlayedSong(track: track(title), voteCount: votes, suggestedBy: by, skipped: skipped);

void main() {
  test('listening time adds up the songs that played, not the skipped ones', () {
    final recap = EventRecap(played: [played('a'), played('b', skipped: true), played('c')]);
    expect(recap.listeningTime, const Duration(seconds: 60));
  });

  test('the most voted song wins, the first to play on a tie', () {
    final recap = EventRecap(
      played: [played('a', votes: 2), played('b', votes: 5), played('c', votes: 5)],
    );
    expect(recap.mostVoted!.track.title, 'b');
  });

  test('the top suggester has the most played songs, the first there on a tie', () {
    final recap = EventRecap(played: [
      played('a', by: 'Neo'),
      played('b', by: 'Trinity'),
      played('c', by: 'Trinity'),
      played('d', by: 'Neo'),
      played('e'),
    ]);
    expect(recap.topSuggester, (name: 'Neo', songs: 2));
  });

  test('an event that played nothing has no highlights', () {
    const recap = EventRecap();
    expect(recap.listeningTime, Duration.zero);
    expect(recap.mostVoted, isNull);
    expect(recap.topSuggester, isNull);
  });

  test('countdowns and listening times read at the grain that matters', () {
    expect(formatCountdown(const Duration(days: 2, hours: 4, minutes: 10)), '2 d 4 h');
    expect(formatCountdown(const Duration(hours: 3, minutes: 20)), '3 h 20 min');
    expect(formatCountdown(const Duration(minutes: 35, seconds: 10)), '35 min');
    expect(formatCountdown(const Duration(seconds: 20)), 'less than a minute');
    expect(formatListeningTime(const Duration(hours: 1, minutes: 5)), '1 h 05 min');
    expect(formatListeningTime(const Duration(minutes: 12, seconds: 30)), '12 min');
    expect(formatListeningTime(const Duration(seconds: 45)), '45 s');
  });
}
