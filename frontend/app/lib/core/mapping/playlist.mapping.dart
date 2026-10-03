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
}
