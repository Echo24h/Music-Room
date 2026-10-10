import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/models/playlist/library_playlist.dart';

LibraryPlaylist libraryPlaylist(
  String id, {
  String name = 'playlist',
  PlaylistRelation relation = PlaylistRelation.mine,
  String owner = 'neo',
  bool ownerIsFriend = false,
  int editors = 1,
  int songs = 0,
}) =>
    LibraryPlaylist(
      publicId: id,
      name: name,
      relation: relation,
      ownerPublicId: owner == 'neo' ? 'u-self' : 'u-$owner',
      ownerName: owner,
      ownerIsFriend: ownerIsFriend,
      editorCount: editors,
      songCount: songs,
    );

void main() {
  final mine = libraryPlaylist('m');
  final shared = libraryPlaylist('s', relation: PlaylistRelation.shared, owner: 'trinity');
  final sharedByFriend = libraryPlaylist('sf',
      relation: PlaylistRelation.shared, owner: 'morpheus', ownerIsFriend: true);
  final friend = libraryPlaylist('f',
      relation: PlaylistRelation.friend, owner: 'morpheus', ownerIsFriend: true);
  final library = [mine, shared, sharedByFriend, friend];

  List<String> ids(LibraryFilter filter) =>
      library.where(filter.matches).map((p) => p.publicId).toList();

  test('each pill filters the library by relation', () {
    expect(ids(LibraryFilter.all), ['m', 's', 'sf', 'f']);
    expect(ids(LibraryFilter.mine), ['m']);
    expect(ids(LibraryFilter.shared), ['s', 'sf']);
  });

  test("a friend's playlist you edit is under both Shared and Friends'", () {
    expect(ids(LibraryFilter.friends), ['sf', 'f']);
  });

  test('the filter round-trips through the address; anything else is All', () {
    for (final filter in LibraryFilter.values) {
      expect(LibraryFilter.fromQuery(filter.queryValue), filter);
    }
    expect(LibraryFilter.all.queryValue, isNull);
    expect(LibraryFilter.fromQuery('nope'), LibraryFilter.all);
    expect(LibraryFilter.fromQuery(null), LibraryFilter.all);
  });

  test('the subtitle names the relation, then editors and songs', () {
    expect(libraryPlaylist('a', editors: 1, songs: 1).subtitle, 'Mine · 1 editor · 1 song');
    expect(libraryPlaylist('a', editors: 3, songs: 24).subtitle, 'Mine · 3 editors · 24 songs');
    expect(shared.relationLabel, 'Shared by trinity');
    expect(friend.relationLabel, "morpheus's playlist");
    expect(libraryPlaylist('p', relation: PlaylistRelation.public, owner: 'smith').relationLabel,
        'Public · by smith');
  });
}
