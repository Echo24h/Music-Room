import 'package:chihuahua/chihuahua.dart';
import 'package:app/gen/music_room/v1/services/playlist/playlist.dart';
import 'package:app/gen/music_room/v1/services/playlist/playlist_commands.dart';
import 'package:app/gen/music_room/v1/services/playlist/playlist_invariants.dart';

/// Concrete domain Aggregate Root for [Playlist], extending the Chihuahua generated [PlaylistBase].
class Playlist extends PlaylistBase with PlaylistInvariantsMixin {
  Playlist({
    required super.aggregateId,
    required super.clockManager,
    super.capabilities,
    super.tracks,
    super.status,
    super.title,
    super.visibility,
    super.editLicense,
  });

  Playlist.fromPersistence({
    required super.snapshot,
    required super.clockManager,
  }) : super.fromPersistence();

  @override
  InvariantGuard<AddSongToPlaylistCommand, PlaylistBase> get maxTracksRule =>
      const MaxTracksRule();
}

/// Domain invariant enforcing that a playlist cannot exceed 100 tracks.
class MaxTracksRule
    implements InvariantGuard<AddSongToPlaylistCommand, PlaylistBase> {
  const MaxTracksRule();

  @override
  InvariantGuardResult evaluate({
    required AddSongToPlaylistCommand command,
    required PlaylistBase aggregate,
    required String actorUserId,
  }) {
    final activeTracks = aggregate.tracks.where((t) => !t.isDeleted).length;
    if (activeTracks >= 100) {
      return const InvariantGuardResult.fail(
        reason: InvariantViolationReason.quotaExceeded,
        message: 'Playlist cannot contain more than 100 songs.',
      );
    }
    return const InvariantGuardResult.pass();
  }
}
