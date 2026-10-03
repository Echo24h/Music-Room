import 'package:flutter/foundation.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/event/event_details.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/features/event/data/event_source.dart';

/// The info page of an event that has not started: the event, who is
/// invited, and the songs lined up so far (a queue seeded from a playlist, or
/// early suggestions).
///
/// Page-level (built and stopped by UpcomingEventPage, see the note in
/// globals/app_router.dart). Read once on [start], again on [refresh]: nothing
/// on this page moves fast enough to need more.
class UpcomingEventStore {
  final EventInfoApi _api;
  final String _eventPublicId;
  final String _userPublicId;

  final ValueNotifier<ItemState<EventSummary>> event = ValueNotifier(ItemState.initial());
  final ValueNotifier<ListState<EventMember>> members = ValueNotifier(ListState.initial());
  final ValueNotifier<ListState<QueueEntry>> queue = ValueNotifier(ListState.initial());

  /// Set by [stop]. A request can outlive the page, and writing to a disposed
  /// notifier throws.
  bool _stopped = false;

  UpcomingEventStore(this._api, this._eventPublicId, this._userPublicId);

  Future<void> start() => refresh();

  /// Each part loads and fails on its own: a guest list that does not load
  /// should not hide the event.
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
      _set(event, ItemState.success(await _api.event(_eventPublicId, _userPublicId)));
    } on AppError catch (error) {
      _set(event, ItemState.error(error, event.value.data));
    }
  }

  Future<void> _loadMembers() async {
    _set(members, ListState.loading(members.value.data));
    try {
      final loaded = await _api.members(_eventPublicId, _userPublicId);
      _set(members, ListState.success(loaded, hasReachedEnd: true));
    } on AppError catch (error) {
      _set(members, ListState.error(error, members.value.data));
    }
  }

  Future<void> _loadQueue() async {
    _set(queue, ListState.loading(queue.value.data));
    try {
      final entries = await _api.queue(_eventPublicId, _userPublicId);
      _set(queue, ListState.success(entries, hasReachedEnd: true));
    } on AppError catch (error) {
      _set(queue, ListState.error(error, queue.value.data));
    }
  }

  void _set<T>(ValueNotifier<T> notifier, T value) {
    if (!_stopped) {
      notifier.value = value;
    }
  }
}
