import 'package:app/core/models/playlist/library_playlist.dart';
import 'package:app/core/models/playlist/playlist_details.dart';
import 'package:app/core/models/playlist/playlist_settings.dart';
import 'package:app/core/models/playlist/playlist_summary.dart';
import 'package:app/gen/music_room/v1/dto/playlist.pb.dart' as $pl_dto;

extension PlaylistDTOMapper on $pl_dto.PlaylistDTO {
  PlaylistSummary toSummary() {
    return PlaylistSummary(
      publicId: publicId,
      name: name,
      coverUrl: coverStorageKey.isNotEmpty ? coverStorageKey : null,
      songCount: songCount,
    );
  }

  PlaylistDetails toDetails() {
    return PlaylistDetails(
      publicId: publicId,
      name: name,
      coverUrl: coverStorageKey.isNotEmpty ? coverStorageKey : null,
      visibility: PlaylistVisibility.fromWire(visibility),
      editLicense: EditLicense.fromWire(editLicense),
      songCount: songCount,
      totalDuration: Duration(seconds: totalDurationSeconds),
      revision: revision.toInt(),
    );
  }

  LibraryPlaylist toLibraryPlaylist({
    required String viewerPublicId,
    bool isFriend = false,
  }) {
    final relation = ownerId.toString() == viewerPublicId
        ? PlaylistRelation.mine
        : isFriend
            ? PlaylistRelation.friend
            : PlaylistRelation.public;

    return LibraryPlaylist(
      publicId: publicId,
      name: name,
      coverUrl: coverStorageKey.isNotEmpty ? coverStorageKey : null,
      songCount: songCount,
      editorCount: 1,
      ownerPublicId: ownerId.toString(),
      ownerName: 'Owner',
      relation: relation,
      ownerIsFriend: isFriend,
    );
  }
}
