import 'package:flutter/material.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/device/user_device.dart';
import 'package:app/features/device/data/device_source.dart';
import 'package:app/features/device/presentation/delegation_error_messages.dart';
import 'package:app/features/device/presentation/stores/event_delegates_store.dart';
import 'package:app/features/device/presentation/widgets/delegate_controls.dart';
import 'package:app/features/event/data/event_source.dart';
import 'package:app/features/user/data/user_source.dart';

/// The event settings' "Who can control the music", for its host (subject
/// V.2.2): the device that plays it, named, and one switch per friend.
///
/// The licences are on that device, the event's speaker: the server checks a
/// delegate against it. Before the host's first play there is none yet, and
/// this device stands in: playing from here makes it the speaker, and picking
/// another one later moves the licences along (SetEventSpeaker).
class MusicControlSection extends StatefulWidget {
  final DelegationApi delegation;
  final SocialApi social;
  final LiveEventApi live;
  final String eventPublicId;
  final String userPublicId;

  /// This install, which stands in for the speaker before there is one.
  final int? thisDeviceId;

  /// The event's invited people, listed first.
  final Set<String> invited;

  const MusicControlSection({
    super.key,
    required this.delegation,
    required this.social,
    required this.live,
    required this.eventPublicId,
    required this.userPublicId,
    required this.thisDeviceId,
    required this.invited,
  });

  @override
  State<MusicControlSection> createState() => _MusicControlSectionState();
}

class _MusicControlSectionState extends State<MusicControlSection> {
  late Future<UserDevice?> _speaker = _findSpeaker();

  Future<UserDevice?> _findSpeaker() async {
    final (:playback, canControl: _) = await widget.live.playback(widget.eventPublicId, widget.userPublicId);
    final devices = await widget.delegation.myDevices(widget.userPublicId);
    final id = playback.speakerDeviceId ?? widget.thisDeviceId;
    return devices.where((d) => d.id == id).firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hint = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return FutureBuilder(
      future: _speaker,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          final error = snapshot.error;
          return Row(
            children: [
              Expanded(
                child: Text(error is AppError
                    ? speakerErrorMessage(error)
                    : 'The device that plays could not be found.'),
              ),
              TextButton(
                onPressed: () => setState(() => _speaker = _findSpeaker()),
                child: const Text('Retry'),
              ),
            ],
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final speaker = snapshot.data;
        if (speaker == null) {
          return Text('Open the event on one of your devices and press play first.', style: hint);
        }
        // A store of its own for another speaker or other invited people;
        // the same one otherwise, whatever rebuilds the page.
        final invited = (widget.invited.toList()..sort()).join(',');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Friends switched on can play, pause, skip and seek the music on '
              '${speaker.name}, the device that plays it, during this event.',
              style: hint,
            ),
            DelegateControls(
              key: ValueKey('${speaker.publicId}|$invited'),
              store: EventDelegatesStore(
                widget.delegation,
                widget.social,
                speaker.publicId,
                widget.eventPublicId,
                widget.userPublicId,
                invited: widget.invited,
              ),
            ),
          ],
        );
      },
    );
  }
}
