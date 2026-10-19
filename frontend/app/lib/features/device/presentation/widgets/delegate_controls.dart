import 'package:flutter/material.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/core/widgets/user_avatar.dart';
import 'package:app/features/device/presentation/delegation_error_messages.dart';
import 'package:app/features/device/presentation/stores/event_delegates_store.dart';

/// The host's friends, one switch each: on = they may play, pause, skip and
/// seek the music during this event, on the device that plays it (subject
/// V.2.2). The event settings' "Who can control the music".
///
/// A part of a page, not a scrolling list of its own. Owns [store]: starts it,
/// and stops it when it goes.
class DelegateControls extends StatefulWidget {
  final EventDelegatesStore store;

  const DelegateControls({super.key, required this.store});

  @override
  State<DelegateControls> createState() => _DelegateControlsState();
}

class _DelegateControlsState extends State<DelegateControls> {
  /// The friend whose switch is in flight: one at a time.
  String? _busyFor;

  /// The last switch's failure, shown under the list, where the host tapped.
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ValueListenableBuilder(
          valueListenable: widget.store.state,
          builder: (context, state, _) => _body(state),
        ),
        if (_error case final error?)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(error, style: TextStyle(color: theme.colorScheme.error)),
          ),
      ],
    );
  }

  Widget _body(ItemState<List<EventDelegate>> state) {
    final delegates = state.data;
    if (delegates == null) {
      if (state.error case final error?) {
        return Row(
          children: [
            Expanded(child: Text(delegationErrorMessage(error))),
            TextButton(onPressed: widget.store.reload, child: const Text('Retry')),
          ],
        );
      }
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (delegates.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text('Add friends first: only a friend can control your music.'),
      );
    }
    return Column(
      children: [
        for (final delegate in delegates)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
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
