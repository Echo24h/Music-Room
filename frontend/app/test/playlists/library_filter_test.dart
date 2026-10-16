import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/models/playlist/library_playlist.dart';

import '../home/fake_home_apis.dart';

void main() {
  final mine = libraryPlaylist('m');
  final shared = libraryPlaylist('s', relation: PlaylistRelation.shared, owner: 'trinity');
  final sharedByFriend = libraryPlaylist('sf',
      relation: PlaylistRelation.shared, owner: 'morpheus', ownerIsFriend: true);
  final friend = libraryPlaylist('f',
      relation: PlaylistRelation.friend, owner: 'morpheus', ownerIsFriend: true);
  test('the filter round-trips through the address; anything else is the Library', () {
    for (final filter in LibraryFilter.values) {
      expect(LibraryFilter.fromQuery(filter.queryValue), filter);
    }
    expect(LibraryFilter.library.queryValue, isNull);
    expect(LibraryFilter.fromQuery('mine'), LibraryFilter.library); // a link from before
    expect(LibraryFilter.fromQuery('nope'), LibraryFilter.library);
    expect(LibraryFilter.fromQuery(null), LibraryFilter.library);
  });

  test("a friend's playlist you edit is labelled Shared", () {
    expect(sharedByFriend.relationLabel, 'Shared by morpheus');
  });

  test('the subtitle names the relation, then editors and songs', () {
    expect(mine.relationLabel, 'Mine');
    expect(libraryPlaylist('a', editors: 1, songs: 1).subtitle, 'Mine · 1 editor · 1 song');
    expect(libraryPlaylist('a', editors: 3, songs: 24).subtitle, 'Mine · 3 editors · 24 songs');
    expect(shared.relationLabel, 'Shared by trinity');
    expect(friend.relationLabel, "morpheus's playlist");
    expect(libraryPlaylist('p', relation: PlaylistRelation.public, owner: 'smith').relationLabel,
        'Public · by smith');
  });
}
