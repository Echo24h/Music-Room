import 'package:fixnum/fixnum.dart';

import 'package:app/core/models/event/event_settings.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/gen/music_room/v1/dto/event.pb.dart';

// gRPC only for now: EventService is called natively, so there is no
// V1MusicEventDTO (OpenAPI) mapper yet. Add one with the web source.

extension MusicEventDTOMapping on MusicEventDTO {
  EventSummary toSummary() => EventSummary(
        publicId: publicId,
        name: name,
        description: description.isEmpty ? null : description,
        status: status,
        startsAt: _time(startsAt),
        endsAt: _time(endsAt),
        createdAt: _time(createdAt) ?? DateTime.fromMillisecondsSinceEpoch(0),
        visibility: EventVisibility.fromWire(visibility),
      );
}

/// Unix seconds, where 0 means not set.
DateTime? _time(Int64 seconds) =>
    seconds == 0 ? null : DateTime.fromMillisecondsSinceEpoch(seconds.toInt() * 1000);
