import 'package:fixnum/fixnum.dart';

import 'package:app/core/mapping/event.mapping.dart';
import 'package:app/core/models/event/event_settings.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/network/app_network.dart';
import 'package:app/core/sources/grpc_source.dart';
import 'package:app/features/event/data/commands/event_grpc_commands.dart';
import 'package:app/gen/music_room/v1/services/event_service.pbgrpc.dart';

/// What the app needs from EventService. An interface so stores can be tested
/// without a channel.
abstract interface class EventApi {
  /// The events of [userPublicId] (the signed-in user; the server checks it
  /// against the session).
  ///
  /// Today that is only the events they host: GetMusicEvents does not list the
  /// ones they joined or were invited to yet (docs/todo.md §3).
  Future<List<EventSummary>> myEvents(String userPublicId);

  /// Creates an event hosted by [hostPublicId] (the signed-in user), planned
  /// from [startsAt] to [endsAt]. The server refuses an end that is not after
  /// the start or is already past; a start in the past is fine.
  Future<EventSummary> createEvent(
    String hostPublicId, {
    required String name,
    String description = '',
    required EventVisibility visibility,
    required VoteLicense voteLicense,
    required DateTime startsAt,
    required DateTime endsAt,
  });
}

/// Native gRPC implementation of [EventApi]. Built with the network's
/// interceptors, so the session token is attached.
class EventGrpcSource extends GrpcSource<void, EventServiceClient> implements EventApi {
  @override
  final EventServiceClient client;

  EventGrpcSource(super.channel, super.interceptors)
      : client = EventServiceClient(channel, interceptors: interceptors);

  static EventGrpcSource from(AppNetwork appNetwork) =>
      GrpcSource.create(appNetwork, EventGrpcSource.new);

  @override
  Future<List<EventSummary>> myEvents(String userPublicId) async {
    final response =
        await GetMusicEventsCommand(GetMusicEventsRequest(userPublicId: userPublicId))(client);
    return [for (final event in response.events) event.toSummary()];
  }

  @override
  Future<EventSummary> createEvent(
    String hostPublicId, {
    required String name,
    String description = '',
    required EventVisibility visibility,
    required VoteLicense voteLicense,
    required DateTime startsAt,
    required DateTime endsAt,
  }) async {
    final response = await CreateEventCommand(CreateEventRequest(
      hostPublicId: hostPublicId,
      name: name,
      description: description,
      visibility: visibility.wire,
      voteLicense: voteLicense.wire,
      startsAt: _seconds(startsAt),
      endsAt: _seconds(endsAt),
    ))(client);
    return response.event.toSummary();
  }
}

/// Unix seconds, as the server takes times.
Int64 _seconds(DateTime time) => Int64(time.millisecondsSinceEpoch ~/ 1000);
