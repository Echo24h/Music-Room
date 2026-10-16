import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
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
import 'package:app/features/event/data/event_source.dart';
import 'package:app/features/event/presentation/stores/event_settings_store.dart';
import 'package:app/features/event/presentation/widgets/venue_map.dart';
import 'package:app/features/event/presentation/widgets/venue_picker_sheet.dart';
import 'package:app/features/user/data/user_source.dart';
import 'package:app/globals/app_router.dart';

/// An event's settings (`/events/:id/settings`), opened from its page: who
/// can find it, who can vote, and its people (subject V.2.1).
///
/// Everyone who can open the event sees all of it; the host and admins
/// change the settings, invited people may invite too, only the host
/// deletes. The server checks each change again.
///
/// Pops with true once the event is deleted, so its page closes as well.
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

  /// The venue of a place-and-time event: picked on a map, then saved with
  /// the event's own times as the window.
  Future<void> _pickVenue(EventSummary event) async {
    final venue = await showModalBottomSheet<EventVenue>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => VenuePickerSheet(
        initial: event.venue,
        positions: widget.positions ?? platformPositionSource(),
        showMap: widget.showMap,
      ),
    );
    if (venue != null) {
      await run(() => _store.setPlaceAndTime(venue), message: _errorMessage);
    }
  }

  Future<void> _delete(String name) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete $name?'),
        content: const Text('It disappears for everyone in it. This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if ((sure ?? false) && await run(_store.delete, message: _errorMessage) && mounted) {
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

  Widget _settings(EventSummary event) {
    final theme = Theme.of(context);
    final hint = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final manage = _store.canManage && !busy;
    final vote = switch (event.voteLicense) {
      'invited_only' => _Vote.invited,
      'location_time' => _Vote.placeAndTime,
      _ => _Vote.everyone,
    };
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
            for (final v in EventVisibility.values) ButtonSegment(value: v, label: Text(v.label)),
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
        SegmentedButton<_Vote>(
          // Three labels on a phone: a check would wrap the last one.
          showSelectedIcon: false,
          segments: [
            const ButtonSegment(value: _Vote.everyone, label: Text('Everyone')),
            const ButtonSegment(value: _Vote.invited, label: Text('Invited')),
            // Its window is the event's own times: none, no window.
            ButtonSegment(
              value: _Vote.placeAndTime,
              label: const Text('Place & time'),
              enabled: window != null,
            ),
          ],
          selected: {vote},
          onSelectionChanged: manage
              ? (picked) => switch (picked.single) {
                    _Vote.everyone => run(() => _store.setVoteLicense(VoteLicense.everyone),
                        message: _errorMessage),
                    _Vote.invited => run(() => _store.setVoteLicense(VoteLicense.invitedOnly),
                        message: _errorMessage),
                    _Vote.placeAndTime => _pickVenue(event),
                  }
              : null,
        ),
        const SizedBox(height: 4),
        Text(
          switch (vote) {
            _Vote.everyone => VoteLicense.everyone.description,
            _Vote.invited => VoteLicense.invitedOnly.description,
            _Vote.placeAndTime => _placeAndTimeText(event),
          },
          style: hint,
        ),
        // Where that is, on a map: still, and a tap changes it.
        if (vote == _Vote.placeAndTime && event.venue != null && widget.showMap) ...[
          const SizedBox(height: 8),
          VenueMap(
            // A new venue, a new map: its center is only read once.
            key: ValueKey(event.venue),
            point: LatLng(event.venue!.latitude, event.venue!.longitude),
            radiusMeters: event.venue!.radiusMeters,
            height: 160,
            interactive: false,
            onTap: manage ? (_) => _pickVenue(event) : null,
          ),
        ],
        if (vote == _Vote.placeAndTime && _store.canManage)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: busy ? null : () => _pickVenue(event),
              icon: const Icon(Icons.edit_location_alt_outlined),
              label: const Text('Change the place'),
            ),
          )
        else if (window == null) ...[
          const SizedBox(height: 4),
          Text("Place & time needs the event's start and end times.", style: hint),
        ],
        if (!_store.canManage) ...[
          const SizedBox(height: 4),
          Text('Only its host and admins can change these.', style: hint),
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
        else
          for (final member in members)
            _MemberTile(
              member: member,
              me: member.publicId == _userPublicId,
              onOpen:
                  member.publicId == null ? null : () => context.push(userPath(member.publicId!)),
            ),
        if (_store.canDelete) ...[
          const SizedBox(height: 32),
          Center(
            child: TextButton.icon(
              onPressed: busy ? null : () => _delete(event.name),
              style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete event'),
            ),
          ),
        ],
      ],
    );
  }
}

/// The three vote licences of V.2.1, as the page offers them.
enum _Vote { everyone, invited, placeAndTime }

/// "Only people within 500 m of the venue can vote, while the event runs
/// (20:00 to 23:00)."
String _placeAndTimeText(EventSummary event) {
  final venue = event.venue;
  final starts = event.startsAt;
  final ends = event.endsAt;
  final where = venue == null
      ? 'at the venue'
      : 'within ${venue.radiusMeters < 1000 ? '${venue.radiusMeters} m' : '${venue.radiusMeters ~/ 1000} km'}'
          ' of the venue (${venue.latitude.toStringAsFixed(4)}, ${venue.longitude.toStringAsFixed(4)})';
  final hours = starts == null || ends == null
      ? ''
      : ' (${DateFormat.Hm().format(starts.toLocal())} to ${DateFormat.Hm().format(ends.toLocal())})';
  return 'Only people $where can suggest songs and vote, while the event runs$hours.';
}

String _errorMessage(AppError error) => switch (error) {
      UnauthorizedError() => "You can't change this event.",
      NotFoundError() => 'This event or this person no longer exists.',
      NetworkError() => 'Cannot reach the server. Check your connection.',
      _ => 'Something went wrong. Please try again.',
    };

/// One person in the event. As the subject does, two kinds only: the host,
/// and the people invited; an admin says so.
class _MemberTile extends StatelessWidget {
  final EventMember member;
  final bool me;
  final VoidCallback? onOpen;

  const _MemberTile({required this.member, required this.me, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: UserAvatar(url: member.avatarUrl, name: member.displayName),
      title: Text(me ? '${member.displayName} (you)' : member.displayName,
          maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: me ? null : onOpen,
      trailing: Text(
        switch (member.role) {
          'owner' => 'Host',
          'admin' => 'Invited · can manage',
          _ => 'Invited',
        },
        style: muted,
      ),
    );
  }
}
