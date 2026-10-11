import 'package:flutter/foundation.dart';
import 'package:fixnum/fixnum.dart';
import 'package:chihuahua/chihuahua.dart';

import 'package:app/core/errors/error_mapper.dart';
import 'package:app/core/mapping/event.mapping.dart';
import 'package:app/core/models/event/event_settings.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/gen/chihuahua/v1/chihuahua.event.dart' as app_events;
import 'package:app/gen/music_room/v1/services/event_service.pb.dart' as $event_pb;

/// The Events tab store: the signed-in user's events.
///
/// Driven directly by Chihuahua command context without legacy EventApi.
class MyEventsStore {
  final ChihuahuaClient client;
  final String _userPublicId;

  final ValueNotifier<ListState<EventSummary>> events = ValueNotifier(ListState.initial());
  bool _stopped = false;

  MyEventsStore(this.client, this._userPublicId);

  Future<void> start() => reload();

  void stop() {
    _stopped = true;
    events.dispose();
  }

  Future<void> reload() async {
    _set(ListState.loading(events.value.data));
    try {
      final req = $event_pb.GetMusicEventsRequest(userPublicId: _userPublicId);
      final (response, _) = await client.commandContext.call<$event_pb.GetMusicEventsRequest, $event_pb.GetMusicEventsResponse>(
        event: app_events.EventRegistry.eventService_getMusicEvents,
        request: req,
      );
      final list = [for (final e in response.events) e.toSummary()];
      _set(ListState.success(list, hasReachedEnd: true));
    } catch (e, st) {
      _set(ListState.error(ErrorMapper.from(e, st), events.value.data));
    }
  }

  Future<EventSummary> create({
    required String name,
    required String description,
    required EventVisibility visibility,
    required VoteLicense voteLicense,
    required DateTime startsAt,
    required DateTime endsAt,
  }) async {
    try {
      final req = $event_pb.CreateEventRequest(
        hostPublicId: _userPublicId,
        name: name,
        description: description,
        visibility: visibility.wire,
        voteLicense: voteLicense.wire,
        startsAt: Int64(startsAt.millisecondsSinceEpoch ~/ 1000),
        endsAt: Int64(endsAt.millisecondsSinceEpoch ~/ 1000),
      );
      final (response, _) = await client.commandContext.call<$event_pb.CreateEventRequest, $event_pb.CreateEventResponse>(
        event: app_events.EventRegistry.eventService_createEvent,
        request: req,
      );
      final created = response.event.toSummary();
      _set(ListState.success([created, ...?events.value.data], hasReachedEnd: true));
      return created;
    } catch (e, st) {
      throw ErrorMapper.from(e, st);
    }
  }

  void _set(ListState<EventSummary> next) {
    if (!_stopped) {
      events.value = next;
    }
  }
}
