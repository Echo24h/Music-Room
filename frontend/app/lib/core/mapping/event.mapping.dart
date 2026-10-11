import 'package:app/core/models/event/event_details.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/models/event/event_settings.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/gen/music_room/v1/dto/event.pb.dart' as $event_dto;
import 'package:app/gen/music_room/v1/dto/song.pb.dart' as $song_dto;
import 'package:app/gen/music_room/v1/dto/playlist.pb.dart' as $pl_dto;
import 'package:app/gen/music_room/v1/services/event_service.pb.dart' as $event_pb;
import 'package:app/gen/music_room/v1/dto/song.model.dart' as $song_model;
import 'package:app/gen/music_room/v1/dto/event.model.dart' as $event_model;

extension MusicEventDTOMapper on $event_dto.MusicEventDTO {
  EventSummary toSummary() {
    return EventSummary(
      publicId: publicId,
      name: name,
      description: description.isNotEmpty ? description : null,
      status: status,
      createdAt: createdAt > 0
          ? DateTime.fromMillisecondsSinceEpoch(createdAt.toInt() * 1000)
          : DateTime.now(),
      startsAt: startsAt > 0
          ? DateTime.fromMillisecondsSinceEpoch(startsAt.toInt() * 1000)
          : null,
      endsAt: endsAt > 0
          ? DateTime.fromMillisecondsSinceEpoch(endsAt.toInt() * 1000)
          : null,
      visibility: EventVisibility.fromWire(visibility),
      voteLicense: voteLicense.isNotEmpty ? voteLicense : 'everyone',
    );
  }

  EventSummary toDomain() => toSummary();
}

extension SongDTOMapper on $song_dto.SongDTO {
  EventTrack toTrack() {
    return EventTrack(
      deezerId: deezerSongId > 0 ? deezerSongId.toInt() : 0,
      title: title,
      artist: artistName,
      album: albumTitle,
      coverUrl: coverUrl.isNotEmpty ? coverUrl : null,
      previewUrl: previewUrl.isNotEmpty ? previewUrl : null,
      duration: Duration(seconds: durationSeconds.toInt()),
    );
  }
}

extension TrackDTOMapper on $pl_dto.TrackDTO {
  EventTrack toTrack() {
    return EventTrack(
      deezerId: int.tryParse(trackId) ?? 0,
      title: title,
      artist: artist,
      album: '',
      coverUrl: null,
      previewUrl: null,
      duration: Duration(milliseconds: durationMs.toInt()),
    );
  }
}

extension EventPlaybackDTOMapper on $event_dto.EventPlaybackDTO {
  EventPlayback toPlayback() {
    return EventPlayback(
      isPaused: isPaused,
      position: Duration(milliseconds: positionMs),
      updatedAt: updatedAt > 0
          ? DateTime.fromMillisecondsSinceEpoch(updatedAt.toInt() * 1000)
          : DateTime.now(),
      currentEntryId: currentQueueEntryId > 0 ? currentQueueEntryId.toInt() : null,
      track: hasCurrentSong() ? currentSong.toTrack() : null,
    );
  }
}

extension EventQueueEntryDTOMapper on $event_dto.EventQueueEntryDTO {
  QueueEntry toQueueEntry({bool viewerHasVoted = false}) {
    return QueueEntry(
      publicId: publicId.isNotEmpty ? publicId : id.toString(),
      voteCount: voteCount.toInt(),
      track: song.toTrack(),
      viewerHasVoted: this.viewerHasVoted || viewerHasVoted,
    );
  }
}

extension SongModelMapper on $song_model.SongDTO {
  EventTrack toTrack() {
    return EventTrack(
      deezerId: deezerSongId > 0 ? deezerSongId.toInt() : 0,
      title: title,
      artist: artistName,
      album: albumTitle,
      coverUrl: coverUrl.isNotEmpty ? coverUrl : null,
      previewUrl: previewUrl.isNotEmpty ? previewUrl : null,
      duration: Duration(seconds: durationSeconds.toInt()),
    );
  }
}

extension EventModelQueueEntryMapper on $event_model.QueueEntry {
  QueueEntry toDomainQueueEntry({bool? viewerHasVoted}) {
    final entryId = queueEntryPublicId.isNotEmpty
        ? queueEntryPublicId
        : (publicId.isNotEmpty ? publicId : id.toString());
    return QueueEntry(
      publicId: entryId,
      voteCount: voteCount.toInt(),
      track: song != null
          ? song!.toTrack()
          : EventTrack(
              deezerId: int.tryParse(entryId) ?? 0,
              title: 'Song $entryId',
              artist: 'Unknown Artist',
              duration: const Duration(seconds: 180),
            ),
      viewerHasVoted: viewerHasVoted ?? this.viewerHasVoted,
    );
  }
}

extension EventMemberDTOMapper on $event_dto.EventMemberDTO {
  EventMember toMember() {
    return EventMember(
      displayName: displayName,
      role: role,
      joinedAt: joinedAt > 0
          ? DateTime.fromMillisecondsSinceEpoch(joinedAt.toInt() * 1000)
          : null,
    );
  }
}

extension EventPlayedSongDTOMapper on $event_dto.EventPlayedSongDTO {
  PlayedSong toPlayedSong() {
    return PlayedSong(
      track: song.toTrack(),
      voteCount: voteCount.toInt(),
      playedAt: playedAt > 0
          ? DateTime.fromMillisecondsSinceEpoch(playedAt.toInt() * 1000)
          : null,
      skipped: skipped,
      suggestedBy: suggestedByName.isNotEmpty ? suggestedByName : null,
    );
  }
}

extension GetEventRecapResponseMapper on $event_pb.GetEventRecapResponse {
  EventRecap toRecap() {
    return EventRecap(
      played: [for (final s in played) s.toPlayedSong()],
      votesCast: votesCast.toInt(),
      songsSuggested: songsSuggested.toInt(),
      participants: participants.toInt(),
      members: members.toInt(),
    );
  }
}
