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
}
