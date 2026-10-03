import 'package:app/core/mapping/event.mapping.dart';
import 'package:app/core/models/playlist/playlist_details.dart';
import 'package:app/core/models/playlist/playlist_settings.dart';
import 'package:app/core/models/playlist/playlist_summary.dart';
import 'package:app/gen/music_room/v1/dto/playlist.pb.dart';
import 'package:app/globals/app_constants.dart';

// gRPC only for now: PlaylistService is called natively, so there is no
// V1PlaylistDTO (OpenAPI) mapper yet. Add one with the web source.

extension PlaylistDTOMapping on PlaylistDTO {
  /// [mediaUrl] turns the cover's storage key into a URL; the default points
  /// at the configured backend, tests pass their own.
  PlaylistSummary toSummary(
          {String Function(String storageKey) mediaUrl = AppConstants.mediaUrl}) =>
      PlaylistSummary(
        publicId: publicId,
        name: name,
        songCount: songCount,
        coverUrl: coverStorageKey.isEmpty ? null : mediaUrl(coverStorageKey),
      );

  PlaylistDetails toDetails(
          {String Function(String storageKey) mediaUrl = AppConstants.mediaUrl}) =>
      PlaylistDetails(
        publicId: publicId,
        name: name,
        coverUrl: coverStorageKey.isEmpty ? null : mediaUrl(coverStorageKey),
        visibility: PlaylistVisibility.fromWire(visibility),
        editLicense: EditLicense.fromWire(editLicense),
        songCount: songCount,
        totalDuration: Duration(seconds: totalDurationSeconds),
        revision: revision.toInt(),
      );
}

extension PlaylistSongDTOMapping on PlaylistSongDTO {
  PlaylistEntry toEntry() => PlaylistEntry(id: id.toInt(), track: song.toTrack());
}
