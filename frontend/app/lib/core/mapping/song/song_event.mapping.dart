import 'package:app/generated/app/v1/contracts.pb.dart';
import 'package:app/core/models/song/song_event.dart';
import 'package:app/core/mapping/mappers.dart';

// The stream events are only define by grpc.

extension SongAddedDTOMappingGRPC on SongAddedDTO {
  SongAdded toDomain() => SongAdded(song.toDomain());
}
extension SongDeletedDTOMappingGRPC on SongDeletedDTO {
  SongDeleted toDomain() => SongDeleted(id);
}

extension ServerHeartbeatDTOMappingGRPC on ServerHeartbeatDTO {
  SongHeartbeat toDomain() => SongHeartbeat(timestamp);
}
