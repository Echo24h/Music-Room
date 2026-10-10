import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/mapping/playlist.mapping.dart';
import 'package:app/core/mapping/event.mapping.dart';
import 'package:app/core/models/playlist/playlist_settings.dart';
import 'package:app/gen/music_room/v1/dto/playlist.pb.dart';

void main() {
  test('a playlist DTO becomes a summary, its cover served from the storage key', () {
    final dto = PlaylistDTO(
      publicId: 'p-1',
      name: 'Road trip',
      songCount: 12,
      coverStorageKey: 'covers/p-1.png',
    );

    final summary = dto.toSummary();
    expect(summary.publicId, 'p-1');
    expect(summary.name, 'Road trip');
    expect(summary.songCount, 12);
    expect(summary.coverUrl, 'covers/p-1.png');
  });

  test('no cover key means no cover', () {
    expect(PlaylistDTO(publicId: 'p-1', name: 'x').toSummary().coverUrl, isNull);
  });

  test("a playlist DTO becomes the page's header, with its settings and revision", () {
    final details = PlaylistDTO(
      publicId: 'p-1',
      name: 'Road trip',
      visibility: 'private',
      editLicense: 'invited_only',
      songCount: 2,
      totalDurationSeconds: 61,
      revision: Int64(7),
    ).toDetails();

    expect(details.visibility, PlaylistVisibility.private);
    expect(details.editLicense, EditLicense.invitedOnly);
    expect(details.totalDuration, const Duration(seconds: 61));
    expect(details.revision, 7);
    expect(details.coverUrl, isNull);
  });

  test('a playlist row keeps its own id and its track info', () {
    final entry = TrackDTO(
      trackId: '3135556',
      title: 'Harder',
      artist: 'Daft Punk',
      durationMs: Int64(180000),
    ).toTrack();

    expect(entry.deezerId, 3135556);
    expect(entry.title, 'Harder');
    expect(entry.artist, 'Daft Punk');
  });
}
