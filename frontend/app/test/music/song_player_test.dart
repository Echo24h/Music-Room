import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/models/event/event_playback.dart';
import 'package:app/features/music/player/song_player.dart';

void main() {
  test('previewUsable: a link with at least a minute left', () {
    final now = DateTime.fromMillisecondsSinceEpoch(1760000000 * 1000);
    expect(previewUsable(null, now), isFalse);
    expect(previewUsable('', now), isFalse);
    expect(previewUsable('https://cdn/x.mp3?hdnea=exp=1760000600~acl=/x', now), isTrue);
    expect(previewUsable('https://cdn/x.mp3?hdnea=exp=1759999000~acl=/x', now), isFalse);
    expect(previewUsable('https://cdn/x.mp3?hdnea=exp=1760000030~acl=/x', now), isFalse);
    expect(previewUsable('https://cdn/x.mp3', now), isTrue);
  });

  test('a song with no preview still plays if it has a Deezer id', () {
    const track = EventTrack(title: 't', artist: 'a', duration: Duration(seconds: 30), deezerId: 3);
    expect(canPlay(track), isTrue);
    expect(canPlay(const EventTrack(title: 't', artist: 'a', duration: Duration(seconds: 30))), isFalse);
  });

  test('sameSong ignores the preview link', () {
    const a = EventTrack(title: 't', artist: 'a', duration: Duration(seconds: 30), deezerId: 3, previewUrl: 'old');
    const b = EventTrack(title: 't', artist: 'a', duration: Duration(seconds: 30), deezerId: 3, previewUrl: 'new');
    expect(sameSong(a, b), isTrue);
    expect(sameSong(null, b), isFalse);
  });

  group('followedIndex: the queue follows a playlist edited while it plays', () {
    // Songs 10, 20, 30, 40; 20 plays (index 1).
    const old = [10, 20, 30, 40];

    test('a song added after it plays next', () {
      expect(followedIndex(old, 1, 20, [10, 20, 50, 30, 40]), 1);
    });

    test('a song moved before it: it stays current, at its new place', () {
      expect(followedIndex(old, 1, 20, [10, 40, 20, 30]), 2);
    });

    test('removed while playing: the next song is the one that came after it', () {
      final at = followedIndex(old, 1, 20, [10, 30, 40]);
      expect(at, 0);
      expect([10, 30, 40][at + 1], 30);
    });

    test('removed with the song after it: the next one still there', () {
      final at = followedIndex(old, 1, 20, [10, 40]);
      expect([10, 40][at + 1], 40);
    });

    test('removed again before it ended: still the song after it', () {
      // 20 was removed: index 0, so that 30 plays next. Then 30 goes too.
      final at = followedIndex([10, 30, 40], 0, 20, [10, 40]);
      expect([10, 40][at + 1], 40);
    });

    test('the last one removed: the next song is the first', () {
      final at = followedIndex(old, 3, 40, [10, 20, 30]);
      expect([10, 20, 30][(at + 1) % 3], 10);
    });

    test('everything replaced: the first new song', () {
      expect(followedIndex(old, 1, 20, [60, 70]), -1);
    });
  });
}
