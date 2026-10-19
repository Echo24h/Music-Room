import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/location/position_source.dart';
import 'package:app/core/models/event/event_details.dart';
import 'package:app/core/models/event/event_settings.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/models/user/friend_summary.dart';
import 'package:app/core/widgets/busy_state.dart';
import 'package:app/core/widgets/invite_friend_sheet.dart';
import 'package:app/core/widgets/user_avatar.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/features/device/data/device_source.dart';
import 'package:app/features/device/presentation/stores/device_store.dart';
import 'package:app/features/device/presentation/widgets/music_control_section.dart';
import 'package:app/features/event/data/event_source.dart';
import 'package:app/features/event/presentation/stores/event_settings_store.dart';
import 'package:app/features/event/presentation/widgets/venue_map.dart';
import 'package:app/features/event/presentation/widgets/venue_editor.dart';
import 'package:app/features/user/data/user_source.dart';
import 'package:app/globals/app_router.dart';

/// An event's settings (`/events/:id/settings`), opened from its page: who
/// can find it, who can vote, and its people (subject V.2.1).
///
/// Everyone who can open the event sees all of it; the host changes the
/// settings and ends it, invited people may invite too. The server checks
/// each change again.
///
/// Pops with true once the event is ended, so its page closes as well.
class EventSettingsPage extends StatefulWidget {
  final String publicId;

  /// A parameter for tests: where the phone is, for "Use my position".
  /// Defaults to [platformPositionSource].
  final PositionSource? positions;

  /// A parameter for tests, which have no network for the map's tiles.
  final bool showMap;

  const EventSettingsPage({
    super.key,
    required this.publicId,
    this.positions,
    this.showMap = true,
  });

  @override
  State<EventSettingsPage> createState() => _EventSettingsPageState();
}

class _EventSettingsPageState extends State<EventSettingsPage> with BusyState<EventSettingsPage> {
  late final EventSettingsStore _store;
  late final String _userPublicId;
  late final PositionSource _positions = widget.positions ?? platformPositionSource();

  /// Place & time picked, or its venue edited, and not saved yet: the venue
  /// as it stands in the editor (null while its coordinates are not a
  /// place). [_placing] false: nothing pending.
  bool _placing = false;
  EventVenue? _draft;

  @override
  void initState() {
    super.initState();
    // The router only lets a signed-in user reach this page.
    _userPublicId = (context.read<SessionStore>().state.value as SignedIn).user.publicId;
    _store = EventSettingsStore(
      context.read<EventInfoApi>(),
      context.read<EventSettingsApi>(),
      context.read<SocialApi>(),
      widget.publicId,
      _userPublicId,
    )..start();
  }

  @override
  void dispose() {
    _store.stop();
    super.dispose();
  }

  Future<void> _invite() async {
    final List<FriendSummary> friends;
    try {
      friends = await _store.invitableFriends();
    } on AppError catch (error) {
      showError(_errorMessage(error));
      return;
    }
    if (!mounted) {
      return;
    }
    final picked = await showModalBottomSheet<FriendSummary>(
      context: context,
      showDragHandle: true,
      builder: (context) => InviteFriendSheet(friends: friends),
    );
    if (picked != null && await run(() => _store.invite(picked), message: _errorMessage)) {
      showInfo('${picked.displayName} is invited now.');
    }
  }

  /// Saves the venue in the editor, with the event's own times as the
  /// window; the licence becomes Place & time if it was not.
  Future<void> _savePlace(EventVenue venue) async {
    if (await run(() => _store.setPlaceAndTime(venue), message: _errorMessage) && mounted) {
      setState(() => _placing = false);
    }
  }

  void _setLicense(VoteLicense license) {
    setState(() => _placing = false);
    run(() => _store.setVoteLicense(license), message: _errorMessage);
  }

  Future<void> _end(String name) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('End $name?'),
        content: const Text('The music stops for everyone and it leaves the lists. '
            'This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('End'),
          ),
        ],
      ),
    );
    if ((sure ?? false) && await run(_store.end, message: _errorMessage) && mounted) {
      // Opened from its page, which closes too; reached directly (a link),
      // the events list is what is left.
      context.canPop() ? context.pop(true) : context.go(eventsRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Event settings')),
      body: ListenableBuilder(
        listenable: Listenable.merge([_store.event, _store.members]),
        builder: (context, _) {
          final state = _store.event.value;
          final event = state.data;
          if (event == null) {
            return state.hasError
                ? Center(
                    child: TextButton(onPressed: _store.refresh, child: const Text('Try again')),
                  )
                : const Center(child: CircularProgressIndicator());
          }
          return RefreshIndicator(onRefresh: _store.refresh, child: _settings(event));
        },
      ),
    );
  }

  Widget _memberTile(EventMember member, Widget? control) => _MemberTile(
        member: member,
        me: member.publicId == _userPublicId,
        control: control,
        onOpen: member.publicId == null ? null : () => context.push(userPath(member.publicId!)),
      );

  /// The invited people with a music-control switch on each of the host's
  /// friends (subject V.2.2), for the host while the event is on: null
  /// otherwise, and without what it needs (a registered device, the
  /// delegation and playback APIs), as in tests that leave them out.
  Widget? _musicControl(EventSummary event, List<EventMember> members) {
    final delegation = context.read<DelegationApi?>();
    final live = context.read<LiveEventApi?>();
    final device = context.read<DeviceStore?>();
    if (!_store.canManage || event.status == 'ended' ||
        delegation == null || live == null || device == null) {
      return null;
    }
    return MusicControlSection(
      delegation: delegation,
      social: context.read<SocialApi>(),
      live: live,
      eventPublicId: widget.publicId,
      userPublicId: _userPublicId,
      thisDeviceId: device.deviceId.value,
      members: members,
      tile: _memberTile,
    );
  }

  Widget _settings(EventSummary event) {
    final theme = Theme.of(context);
    final hint = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final manage = _store.canManage && !busy;
    final saved = VoteChoice.fromWire(event.voteLicense);
    // Shown as chosen while its venue is being set, before it is saved.
    final vote = _placing ? VoteChoice.placeAndTime : saved;
    final venue = _placing ? _draft : event.venue;
    final window = voteWindowFor(event.startsAt, event.endsAt);
    final members = _store.members.value.data;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Text(event.name, style: theme.textTheme.titleLarge),
        const SizedBox(height: 16),
        Text('Who can find it', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<EventVisibility>(
          segments: [
            for (final v in EventVisibility.values) ButtonSegment(value: v, label: _Fit(v.label)),
          ],
          selected: {event.visibility},
          onSelectionChanged: manage
              ? (picked) => run(() => _store.setVisibility(picked.single), message: _errorMessage)
              : null,
        ),
        const SizedBox(height: 4),
        Text(event.visibility.description, style: hint),
        const SizedBox(height: 16),
        Text('Who can vote', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<VoteChoice>(
          // Three labels and a check on a phone: less padding, and a label that
          // shrinks rather than wrap (_Fit).
          style: SegmentedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          segments: [
            ButtonSegment(value: VoteChoice.everyone, label: _Fit(VoteChoice.everyone.label)),
            ButtonSegment(value: VoteChoice.invited, label: _Fit(VoteChoice.invited.label)),
            // Its window is the event's own times: none, no window.
            ButtonSegment(
              value: VoteChoice.placeAndTime,
              label: _Fit(VoteChoice.placeAndTime.label),
              enabled: window != null,
            ),
          ],
          selected: {vote},
          onSelectionChanged: manage
              ? (picked) => switch (picked.single) {
                    VoteChoice.everyone => _setLicense(VoteLicense.everyone),
                    VoteChoice.invited => _setLicense(VoteLicense.invitedOnly),
                    VoteChoice.placeAndTime => setState(() {
                        _placing = true;
                        _draft = event.venue ?? defaultVenue;
                      }),
                  }
              : null,
        ),
        const SizedBox(height: 4),
        Text(
          switch (vote) {
            VoteChoice.everyone => VoteLicense.everyone.description,
            VoteChoice.invited => VoteLicense.invitedOnly.description,
            VoteChoice.placeAndTime => placeAndTimeText(venue, event.startsAt, event.endsAt),
          },
          style: hint,
        ),
        // Where that is: the host edits it right here, and saves it; the
        // others see it on a map.
        if (vote == VoteChoice.placeAndTime && _store.canManage) ...[
          const SizedBox(height: 12),
          VenueEditor(
            // A saved venue starts the editor over from it.
            key: ValueKey(event.venue),
            initial: event.venue ?? defaultVenue,
            positions: _positions,
            showMap: widget.showMap,
            enabled: !busy,
            onChanged: (edited) => setState(() {
              _placing = true;
              _draft = edited;
            }),
          ),
          if (_placing) ...[
            const SizedBox(height: 12),
            FilledButton(
              onPressed: busy || _draft == null ? null : () => _savePlace(_draft!),
              child: const Text('Save the place'),
            ),
          ],
        ] else if (vote == VoteChoice.placeAndTime && event.venue != null && widget.showMap) ...[
          const SizedBox(height: 8),
          VenueMap(
            key: ValueKey(event.venue),
            point: LatLng(event.venue!.latitude, event.venue!.longitude),
            radiusMeters: event.venue!.radiusMeters,
            height: 160,
            interactive: false,
          ),
        ] else if (window == null) ...[
          const SizedBox(height: 4),
          Text("Place & time needs the event's start and end times.", style: hint),
        ],
        if (!_store.canManage) ...[
          const SizedBox(height: 4),
          Text('Only its host can change these.', style: hint),
        ],
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                members == null ? 'Invited people' : 'Invited people (${members.length})',
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (_store.canInvite)
              TextButton.icon(
                onPressed: busy ? null : _invite,
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: const Text('Invite'),
              ),
          ],
        ),
        if (members == null)
          _store.members.value.hasError
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('The invited people could not be loaded. Pull to retry.'),
                )
              : const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                )
        // The host's friends among them can be given the music's control.
        else if (_musicControl(event, members) case final withControl?)
          withControl
        else
          for (final member in members) _memberTile(member, null),
        if (_store.canEnd && event.status != 'ended') ...[
          const SizedBox(height: 32),
          Center(
            child: TextButton.icon(
              onPressed: busy ? null : () => _end(event.name),
              style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
              icon: const Icon(Icons.stop_circle_outlined),
              label: const Text('End event'),
            ),
          ),
        ],
      ],
    );
  }
}

String _errorMessage(AppError error) => switch (error) {
      UnauthorizedError() => "You can't change this event.",
      NotFoundError() => 'This event or this person no longer exists.',
      NetworkError() => 'Cannot reach the server. Check your connection.',
      _ => 'Something went wrong. Please try again.',
    };

/// One person in the event. As the subject does, two kinds only: the host,
/// and the people invited; an admin says so.
/// One of the event's people: their role on the right, or under their name
/// when [control] (the host's music-control switch) takes the right.
class _MemberTile extends StatelessWidget {
  final EventMember member;
  final bool me;
  final Widget? control;
  final VoidCallback? onOpen;

  const _MemberTile({required this.member, required this.me, this.control, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant);
    final role = Text(
      switch (member.role) {
        'owner' => 'Host',
        _ => 'Invited',
      },
      style: muted,
    );
    final control = this.control;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: UserAvatar(url: member.avatarUrl, name: member.displayName),
      title: Text(me ? '${member.displayName} (you)' : member.displayName,
          maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: control == null ? null : role,
      onTap: me ? null : onOpen,
      trailing: control ?? role,
    );
  }
}

/// A segment label on one line, a little smaller when it does not fit.
class _Fit extends StatelessWidget {
  final String text;

  const _Fit(this.text);

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
}
