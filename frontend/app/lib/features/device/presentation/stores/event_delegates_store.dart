import 'package:flutter/foundation.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/device/control_license.dart';
import 'package:app/core/models/user/friend_summary.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/features/device/data/device_source.dart';
import 'package:app/features/user/data/user_source.dart';

/// One friend in the "Delegate controls" sheet, and the licence that lets
/// them control the music on this device, if any.
typedef EventDelegate = ({
  FriendSummary friend,

  /// The licence to revoke to take control back; null when they have none.
  int? licenseId,

  /// The licence is a standing one ("in every event"), made outside this
  /// sheet: switching it off takes back that one.
  bool standing,
});

/// The event player's "Delegate controls" sheet (subject V.2.2): which of the
/// host's friends may control the music on this device during this event.
///
/// The licence is on this device, the one the host plays from: the server
/// checks a delegate against the event's speaker, which is the device of the
/// host's first play.
///
/// Page-level, built when the sheet opens. [start] reports failure through
/// [state]; [toggle] throws [AppError] and leaves [state] as it was, so the
/// sheet shows the error where the host tapped.
class EventDelegatesStore {
  final DelegationApi _delegation;
  final SocialApi _social;
  final String _devicePublicId;
  final String _eventPublicId;
  final String _userPublicId;

  final ValueNotifier<ItemState<List<EventDelegate>>> state = ValueNotifier(ItemState.initial());

  /// Set by [stop]: a toggle can outlive the sheet.
  bool _stopped = false;

  EventDelegatesStore(
    this._delegation,
    this._social,
    this._devicePublicId,
    this._eventPublicId,
    this._userPublicId,
  );

  Future<void> start() => reload();

  void stop() {
    _stopped = true;
    state.dispose();
  }

  void _set(ItemState<List<EventDelegate>> next) {
    if (!_stopped) {
      state.value = next;
    }
  }

  Future<void> reload() async {
    _set(ItemState.loading(state.value.data));
    try {
      final friends = await _social.friends(_userPublicId);
      final licenses = await _delegation.licenses(_devicePublicId);
      _set(ItemState.success([
        for (final friend in friends) _delegate(friend, licenses),
      ]));
    } on AppError catch (error) {
      _set(ItemState.error(error, state.value.data));
    }
  }

  EventDelegate _delegate(FriendSummary friend, List<ControlLicense> licenses) {
    final theirs = licenses.where((l) => l.granteePublicId == friend.publicId);
    // This event's licence first: switching off takes back the narrowest
    // one, the kind this sheet gives.
    final license = theirs.where((l) => l.eventPublicId == _eventPublicId).firstOrNull ??
        theirs.where((l) => l.eventPublicId == null).firstOrNull;
    return (
      friend: friend,
      licenseId: license?.id,
      standing: license != null && license.eventPublicId == null,
    );
  }

  /// Gives [delegate] control for this event, or takes back the licence they
  /// have. Refetches rather than editing the list: the licence id comes from
  /// the server.
  Future<void> toggle(EventDelegate delegate) async {
    final licenseId = delegate.licenseId;
    if (licenseId == null) {
      await _delegation.grant(_devicePublicId, delegate.friend.publicId, _eventPublicId);
    } else {
      await _delegation.revoke(_devicePublicId, licenseId);
    }
    await reload();
  }
}
