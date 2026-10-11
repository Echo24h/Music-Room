import 'package:app/gen/music_room/v1/services/event/event.dart';

/// Concrete domain Aggregate Root for [Event], extending the Chihuahua generated [EventBase].
class Event extends EventBase {
  Event({
    required super.aggregateId,
    required super.clockManager,
    super.capabilities,
    super.queueEntries,
    super.status,
    super.voteLicense,
    super.voteCount,
    super.currentTrackId,
    super.isPaused,
    super.positionMs,
  });

  Event.fromPersistence({
    required super.snapshot,
    required super.clockManager,
  }) : super.fromPersistence();
}
