import 'package:flutter/foundation.dart';
import 'package:chihuahua/chihuahua.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/mapping/event.mapping.dart';
import 'package:app/core/models/event/event_details.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/gen/music_room/v1/services/event_service.pb.dart' as $event_pb;

/// The recap of a past event.
///
/// Driven directly by Chihuahua command context without legacy EventInfoApi.
class EventRecapStore {
  final ChihuahuaClient client;
  final String _eventPublicId;
  final String _userPublicId;

  final ValueNotifier<ItemState<EventSummary>> event = ValueNotifier(ItemState.initial());
  final ValueNotifier<ItemState<EventRecap>> recap = ValueNotifier(ItemState.initial());

  bool _stopped = false;

  EventRecapStore(this.client, this._eventPublicId, this._userPublicId);

  Future<void> start() => refresh();

  Future<void> refresh() async {
    await Future.wait([_loadEvent(), _loadRecap()]);
  }

  void stop() {
    _stopped = true;
    event.dispose();
    recap.dispose();
  }

  Future<void> _loadEvent() async {
    _set(event, ItemState.loading(event.value.data));
    try {
      final req = $event_pb.GetMusicEventRequest(
        publicId: _eventPublicId,
        viewerPublicId: _userPublicId,
      );
      final (response, _) = await client.commandContext.call<$event_pb.GetMusicEventRequest, $event_pb.GetMusicEventResponse>(
        event: 'EventService.GetMusicEvent',
        request: req,
      );
      _set(event, ItemState.success(response.event.toSummary()));
    } on AppError catch (error) {
      _set(event, ItemState.error(error, event.value.data));
    } catch (e) {
      _set(event, ItemState.error(UnknownError(e.toString()), event.value.data));
    }
  }

  Future<void> _loadRecap() async {
    _set(recap, ItemState.loading(recap.value.data));
    try {
      final req = $event_pb.GetEventRecapRequest(
        eventPublicId: _eventPublicId,
        viewerPublicId: _userPublicId,
      );
      final (response, _) = await client.commandContext.call<$event_pb.GetEventRecapRequest, $event_pb.GetEventRecapResponse>(
        event: 'EventService.GetEventRecap',
        request: req,
      );
      _set(recap, ItemState.success(response.toRecap()));
    } on AppError catch (error) {
      _set(recap, ItemState.error(error, recap.value.data));
    } catch (e) {
      _set(recap, ItemState.error(UnknownError(e.toString()), recap.value.data));
    }
  }

  void _set<T>(ValueNotifier<T> notifier, T value) {
    if (!_stopped) {
      notifier.value = value;
    }
  }
}
