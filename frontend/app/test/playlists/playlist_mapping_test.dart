import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/mapping/playlist.mapping.dart';
import 'package:app/gen/music_room/v1/dto/playlist.pb.dart';

void main() {
  String media(String key) => 'http://media.test/$key';

  test('a playlist DTO becomes a summary, its cover served from the media URL', () {
    final dto = PlaylistDTO(
      publicId: 'p-1',
      name: 'Road trip',
      songCount: 12,
      coverStorageKey: 'covers/p-1.png',
    );

    final summary = dto.toSummary(mediaUrl: media);
    expect(summary.publicId, 'p-1');
    expect(summary.name, 'Road trip');
    expect(summary.songCount, 12);
    expect(summary.coverUrl, 'http://media.test/covers/p-1.png');
  });

  test('no cover key means no cover', () {
    expect(PlaylistDTO(publicId: 'p-1', name: 'x').toSummary(mediaUrl: media).coverUrl, isNull);
  });
}
