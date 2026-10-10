import 'package:flutter/foundation.dart';
import 'package:chihuahua/chihuahua.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/mapping/event.mapping.dart';
import 'package:app/core/models/event/event_details.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/gen/music_room/v1/services/event_service.pb.dart' as $event_pb;

/// The info page of an event that has not started.
///
/// Driven directly by Chihuahua command context without legacy EventInfoApi.
class UpcomingEventStore {
  final ChihuahuaClient client;
  final String _eventPublicId;
  final String _userPublicId;

  final ValueNotifier<ItemState<EventSummary>> event = ValueNotifier(ItemState.initial());
  final ValueNotifier<ListState<EventMember>> members = ValueNotifier(ListState.initial());
  final ValueNotifier<ListState<QueueEntry>> queue = ValueNotifier(ListState.initial());

  bool _stopped = false;

  UpcomingEventStore(this.client, this._eventPublicId, this._userPublicId);

  Future<void> start() => refresh();

  Future<void> refresh() async {
    await Future.wait([_loadEvent(), _loadMembers(), _loadQueue()]);
  }

  void stop() {
    _stopped = true;
    event.dispose();
    members.dispose();
    queue.dispose();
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

  Future<void> _loadMembers() async {
    _set(members, ListState.loading(members.value.data));
    try {
      final req = $event_pb.ListEventMembersRequest(
        eventPublicId: _eventPublicId,
        viewerPublicId: _userPublicId,
      );
      final (response, _) = await client.commandContext.call<$event_pb.ListEventMembersRequest, $event_pb.ListEventMembersResponse>(
        event: 'EventService.ListEventMembers',
        request: req,
      );
      final loaded = [
        for (final m in response.members)
          EventMember(
            displayName: m.displayName,
            role: m.role,
            joinedAt: m.hasJoinedAt() ? DateTime.fromMillisecondsSinceEpoch(m.joinedAt.toInt() * 1000) : null,
          )
      ];
      _set(members, ListState.success(loaded, hasReachedEnd: true));
    } on AppError catch (error) {
      _set(members, ListState.error(error, members.value.data));
    } catch (e) {
      _set(members, ListState.error(UnknownError(e.toString()), members.value.data));
    }
  }

  Future<void> _loadQueue() async {
    _set(queue, ListState.loading(queue.value.data));
    try {
      final req = $event_pb.ListEventQueueRequest(
        eventPublicId: _eventPublicId,
        viewerPublicId: _userPublicId,
      );
      final (response, _) = await client.commandContext.call<$event_pb.ListEventQueueRequest, $event_pb.ListEventQueueResponse>(
        event: 'EventService.ListEventQueue',
        request: req,
      );
      final loaded = [for (final q in response.queue) q.toQueueEntry()];
      _set(queue, ListState.success(loaded, hasReachedEnd: true));
    } on AppError catch (error) {
      _set(queue, ListState.error(error, queue.value.data));
    } catch (e) {
      _set(queue, ListState.error(UnknownError(e.toString()), queue.value.data));
    }
  }

  void _set<T>(ValueNotifier<T> notifier, T value) {
    if (!_stopped) {
      notifier.value = value;
    }
  }
}
