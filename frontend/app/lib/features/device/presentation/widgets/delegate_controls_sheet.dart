import 'package:flutter/material.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/core/widgets/user_avatar.dart';
import 'package:app/features/device/data/device_source.dart';
import 'package:app/features/device/presentation/delegation_error_messages.dart';
import 'package:app/features/device/presentation/stores/event_delegates_store.dart';
import 'package:app/features/user/data/user_source.dart';

/// Opens the host's "Delegate controls" sheet over the event player: one
/// switch per friend, on = they may play, pause, skip and seek during this
/// event, on this device (subject V.2.2).
Future<void> showDelegateControlsSheet(
  BuildContext context, {
  required DelegationApi delegation,
  required SocialApi social,
  required String devicePublicId,
  required String eventPublicId,
  required String userPublicId,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => DelegateControlsSheet(
        store: EventDelegatesStore(
          delegation,
          social,
          devicePublicId,
          eventPublicId,
          userPublicId,
        ),
      ),
    );

/// The sheet itself. Owns [store]: starts it, and stops it when the sheet
/// closes.
class DelegateControlsSheet extends StatefulWidget {
  final EventDelegatesStore store;

  const DelegateControlsSheet({super.key, required this.store});

  @override
  State<DelegateControlsSheet> createState() => _DelegateControlsSheetState();
}

class _DelegateControlsSheetState extends State<DelegateControlsSheet> {
  /// The friend whose switch is in flight: one at a time.
  String? _busyFor;

  /// The last switch's failure, shown in the sheet: a snack bar would open
  /// under it.
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.store.start();
  }

  @override
  void dispose() {
    widget.store.stop();
    super.dispose();
  }

  Future<void> _toggle(EventDelegate delegate) async {
    if (_busyFor != null) {
      return;
    }
    setState(() {
      _busyFor = delegate.friend.publicId;
      _error = null;
    });
    try {
      await widget.store.toggle(delegate);
    } on AppError catch (error) {
      if (mounted) {
        setState(() => _error = delegationErrorMessage(error));
      }
    } finally {
      if (mounted) {
        setState(() => _busyFor = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text('Delegate controls', style: theme.textTheme.titleMedium),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              'Friends switched on can play, pause, skip and seek the music, on the device '
              'that plays it, during this event.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          if (_error case final error?)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(error, style: TextStyle(color: theme.colorScheme.error)),
            ),
          Flexible(
            child: ValueListenableBuilder(
              valueListenable: widget.store.state,
              builder: (context, state, _) => _body(state),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(ItemState<List<EventDelegate>> state) {
    final delegates = state.data;
    if (delegates == null) {
      if (state.error case final error?) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Row(
            children: [
              Expanded(child: Text(delegationErrorMessage(error))),
              TextButton(onPressed: widget.store.reload, child: const Text('Retry')),
            ],
          ),
        );
      }
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (delegates.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Text('Add friends first: only a friend can control your music.'),
      );
    }
    return ListView(
      shrinkWrap: true,
      children: [
        for (final delegate in delegates)
          SwitchListTile(
            secondary: UserAvatar(
              url: delegate.friend.avatarUrl,
              name: delegate.friend.displayName,
            ),
            title: Text(delegate.friend.displayName),
            subtitle: delegate.standing ? const Text('Can control in every event') : null,
            value: delegate.licenseId != null,
            onChanged: _busyFor == null ? (_) => _toggle(delegate) : null,
          ),
      ],
    );
  }
}
