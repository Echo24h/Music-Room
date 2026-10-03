import 'package:flutter/foundation.dart';

/// How the signed-in user relates to a playlist, as the Playlists tab labels
/// it. Exactly one per playlist, decided by the server in this order of
/// precedence: a playlist you own is [mine] even if a friend edits it with
/// you, one you were invited to is [shared] even if its owner is a friend.
enum PlaylistRelation {
  /// You own it.
  mine,

  /// You are a member (an editor) but not the owner.
  shared,

  /// A friend owns it and you are not a member: you see it because it is
  /// public.
  friend,

  /// A public playlist with no other tie to you (Public pill, search).
  public,
}

/// A playlist as the Playlists tab lists it.
@immutable
class LibraryPlaylist {
  final String publicId;
  final String name;

  /// The first song's album art, null for an empty playlist.
  final String? coverUrl;
  final int songCount;

  /// Everyone who may edit it as a member: the owner, admins and editors. A
  /// playlist nobody was invited to has 1. People who may edit only because
  /// the licence is "everyone" are not counted: they are not a list.
  final int editorCount;
  final String ownerPublicId;
  final String ownerName;
  final PlaylistRelation relation;

  /// Separate from [relation] so a friend's playlist you edit is both under
  /// Shared (its label) and under Friends'.
  final bool ownerIsFriend;

  const LibraryPlaylist({
    required this.publicId,
    required this.name,
    required this.songCount,
    required this.editorCount,
    required this.ownerPublicId,
    required this.ownerName,
    required this.relation,
    this.ownerIsFriend = false,
    this.coverUrl,
  });

  /// "Mine", "Shared by neo", "neo's playlist" or "Public · by neo".
  String get relationLabel => switch (relation) {
        PlaylistRelation.mine => 'Mine',
        PlaylistRelation.shared => 'Shared by $ownerName',
        PlaylistRelation.friend => "$ownerName's playlist",
        PlaylistRelation.public => 'Public · by $ownerName',
      };

  /// The line under the name: "Mine · 3 editors · 24 songs".
  String get subtitle => [
        relationLabel,
        editorCount == 1 ? '1 editor' : '$editorCount editors',
        songCount == 1 ? '1 song' : '$songCount songs',
      ].join(' · ');

  @override
  bool operator ==(Object other) =>
      other is LibraryPlaylist &&
      other.publicId == publicId &&
      other.name == name &&
      other.coverUrl == coverUrl &&
      other.songCount == songCount &&
      other.editorCount == editorCount &&
      other.ownerPublicId == ownerPublicId &&
      other.ownerName == ownerName &&
      other.relation == relation &&
      other.ownerIsFriend == ownerIsFriend;

  @override
  int get hashCode => Object.hash(publicId, name, coverUrl, songCount, editorCount, ownerPublicId,
      ownerName, relation, ownerIsFriend);
}

/// The pills of the Playlists tab. Every one but [public] filters the
/// library the page already has; [public] lists and searches every public
/// playlist instead.
enum LibraryFilter {
  all('All'),
  mine('Mine'),
  shared('Shared with me'),
  friends("Friends'"),
  public('Public');

  final String label;

  const LibraryFilter(this.label);

  /// The `filter` query parameter (`/playlists?filter=mine`); null for [all],
  /// which is the page's address without one.
  String? get queryValue => this == all ? null : name;

  /// An unknown or missing value is [all].
  static LibraryFilter fromQuery(String? value) =>
      values.firstWhere((f) => f.name == value, orElse: () => all);

  /// Whether [playlist], from the library, shows under this pill. All is the
  /// whole library (mine, shared and friends'), not every public playlist.
  bool matches(LibraryPlaylist playlist) => switch (this) {
        all => true,
        mine => playlist.relation == PlaylistRelation.mine,
        shared => playlist.relation == PlaylistRelation.shared,
        friends => playlist.ownerIsFriend,
        public => playlist.relation == PlaylistRelation.public,
      };
}

/// One page of public playlists (not named PlaylistPage: that is the
/// mockup screen in pages/playlist_page.dart). [nextPageToken] is null on the last one.
@immutable
class PlaylistResults {
  final List<LibraryPlaylist> items;
  final String? nextPageToken;

  const PlaylistResults(this.items, {this.nextPageToken});

  static const empty = PlaylistResults([]);
}
