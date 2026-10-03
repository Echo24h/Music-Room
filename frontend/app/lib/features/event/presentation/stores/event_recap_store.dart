import 'package:flutter/foundation.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/event/event_details.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/features/event/data/event_source.dart';

/// The recap of a past event: the event, and what it played (GetEventRecap).
///
/// Page-level (built and stopped by EventRecapPage, see the note in
/// globals/app_router.dart). A past event no longer changes, so it is read
/// once; [refresh] is there for pull-to-refresh and Retry.
class EventRecapStore {
  final EventInfoApi _api;
  final String _eventPublicId;
  final String _userPublicId;

  final ValueNotifier<ItemState<EventSummary>> event = ValueNotifier(ItemState.initial());
  final ValueNotifier<ItemState<EventRecap>> recap = ValueNotifier(ItemState.initial());

  /// Set by [stop]. A request can outlive the page, and writing to a disposed
  /// notifier throws.
  bool _stopped = false;

  EventRecapStore(this._api, this._eventPublicId, this._userPublicId);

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
      _set(event, ItemState.success(await _api.event(_eventPublicId, _userPublicId)));
    } on AppError catch (error) {
      _set(event, ItemState.error(error, event.value.data));
    }
  }

  Future<void> _loadRecap() async {
    _set(recap, ItemState.loading(recap.value.data));
    try {
      _set(recap, ItemState.success(await _api.recap(_eventPublicId, _userPublicId)));
    } on AppError catch (error) {
      _set(recap, ItemState.error(error, recap.value.data));
    }
  }

  void _set<T>(ValueNotifier<T> notifier, T value) {
    if (!_stopped) {
      notifier.value = value;
    }
  }
}
