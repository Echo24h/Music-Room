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
import 'package:app/core/theme/app_dimens.dart';
import 'package:app/core/widgets/busy_state.dart';
import 'package:app/core/widgets/confirm_dialog.dart';
import 'package:app/core/widgets/danger_action_button.dart';
import 'package:app/core/widgets/invite_friend_sheet.dart';
import 'package:app/core/widgets/settings_members_section.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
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
    final sure = await showConfirmDialog(
      context,
      title: 'End $name?',
      content: 'The music stops for everyone and it leaves the lists. '
          'This cannot be undone.',
      confirmLabel: 'End',
    );
    if (sure && await run(_store.end, message: _errorMessage) && mounted) {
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
    final manage = _store.canManage && !busy;
    final saved = VoteChoice.fromWire(event.voteLicense);
    // Shown as chosen while its venue is being set, before it is saved.
    final vote = _placing ? VoteChoice.placeAndTime : saved;
    final venue = _placing ? _draft : event.venue;
    final window = voteWindowFor(event.startsAt, event.endsAt);
    final members = _store.members.value.data;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppDimens.settingsPagePadding,
      children: [
        Text(event.name, style: theme.textTheme.titleLarge),
        const SizedBox(height: AppDimens.spacingM),
        _EventVisibilitySection(
          visibility: event.visibility,
          enabled: manage,
          onChanged: (v) => run(() => _store.setVisibility(v), message: _errorMessage),
        ),
        const SizedBox(height: AppDimens.spacingM),
        _EventVotingSection(
          event: event,
          vote: vote,
          venue: venue,
          window: window,
          canManage: _store.canManage,
          enabled: manage,
          busy: busy,
          placing: _placing,
          draft: _draft,
          positions: _positions,
          showMap: widget.showMap,
          onVoteChanged: (choice) => switch (choice) {
            VoteChoice.everyone => _setLicense(VoteLicense.everyone),
            VoteChoice.invited => _setLicense(VoteLicense.invitedOnly),
            VoteChoice.placeAndTime => setState(() {
                _placing = true;
                _draft = event.venue ?? defaultVenue;
              }),
          },
          onDraftChanged: (edited) => setState(() {
            _placing = true;
            _draft = edited;
          }),
          onSavePlace: _savePlace,
        ),
        const SizedBox(height: AppDimens.spacingL),
        SettingsMembersSection<EventMember>(
          members: members,
          hasError: _store.members.value.hasError,
          currentUserId: _userPublicId,
          canInvite: _store.canInvite,
          onInvite: busy ? null : _invite,
          displayName: (m) => m.displayName,
          avatarUrl: (m) => m.avatarUrl,
          publicId: (m) => m.publicId,
          roleLabel: (m) => m.role == 'owner' ? 'Host' : 'Invited',
        ),
        if (_store.canEnd && event.status != 'ended')
          DangerActionButton(
            icon: Icons.stop_circle_outlined,
            label: 'End event',
            onPressed: busy ? null : () => _end(event.name),
          ),
      ],
    );
  }
}

class _EventVisibilitySection extends StatelessWidget {
  final EventVisibility visibility;
  final bool enabled;
  final ValueChanged<EventVisibility> onChanged;

  const _EventVisibilitySection({
    required this.visibility,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hint = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Who can find it', style: theme.textTheme.titleSmall),
        const SizedBox(height: AppDimens.spacingXS),
        SegmentedButton<EventVisibility>(
          segments: [
            for (final v in EventVisibility.values) ButtonSegment(value: v, label: _Fit(v.label)),
          ],
          selected: {visibility},
          onSelectionChanged: enabled ? (picked) => onChanged(picked.single) : null,
        ),
        const SizedBox(height: AppDimens.spacingXXS),
        Text(visibility.description, style: hint),
      ],
    );
  }
}

class _EventVotingSection extends StatelessWidget {
  final EventSummary event;
  final VoteChoice vote;
  final EventVenue? venue;
  final Object? window;
  final bool canManage;
  final bool enabled;
  final bool busy;
  final bool placing;
  final EventVenue? draft;
  final PositionSource positions;
  final bool showMap;
  final ValueChanged<VoteChoice> onVoteChanged;
  final ValueChanged<EventVenue?> onDraftChanged;
  final ValueChanged<EventVenue> onSavePlace;

  const _EventVotingSection({
    required this.event,
    required this.vote,
    required this.venue,
    required this.window,
    required this.canManage,
    required this.enabled,
    required this.busy,
    required this.placing,
    required this.draft,
    required this.positions,
    required this.showMap,
    required this.onVoteChanged,
    required this.onDraftChanged,
    required this.onSavePlace,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hint = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Who can vote', style: theme.textTheme.titleSmall),
        const SizedBox(height: AppDimens.spacingXS),
        SegmentedButton<VoteChoice>(
          style: SegmentedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          segments: [
            ButtonSegment(value: VoteChoice.everyone, label: _Fit(VoteChoice.everyone.label)),
            ButtonSegment(value: VoteChoice.invited, label: _Fit(VoteChoice.invited.label)),
            ButtonSegment(
              value: VoteChoice.placeAndTime,
              label: _Fit(VoteChoice.placeAndTime.label),
              enabled: window != null,
            ),
          ],
          selected: {vote},
          onSelectionChanged: enabled ? (picked) => onVoteChanged(picked.single) : null,
        ),
        const SizedBox(height: AppDimens.spacingXXS),
        Text(
          switch (vote) {
            VoteChoice.everyone => VoteLicense.everyone.description,
            VoteChoice.invited => VoteLicense.invitedOnly.description,
            VoteChoice.placeAndTime => placeAndTimeText(venue, event.startsAt, event.endsAt),
          },
          style: hint,
        ),
        if (vote == VoteChoice.placeAndTime && canManage) ...[
          const SizedBox(height: AppDimens.spacingS),
          VenueEditor(
            key: ValueKey(event.venue),
            initial: event.venue ?? defaultVenue,
            positions: positions,
            showMap: showMap,
            enabled: !busy,
            onChanged: onDraftChanged,
          ),
          if (placing) ...[
            const SizedBox(height: AppDimens.spacingS),
            FilledButton(
              onPressed: busy || draft == null ? null : () => onSavePlace(draft!),
              child: const Text('Save the place'),
            ),
          ],
        ] else if (vote == VoteChoice.placeAndTime && event.venue != null && showMap) ...[
          const SizedBox(height: AppDimens.spacingXS),
          VenueMap(
            key: ValueKey(event.venue),
            point: LatLng(event.venue!.latitude, event.venue!.longitude),
            radiusMeters: event.venue!.radiusMeters,
            height: 160,
            interactive: false,
          ),
        ] else if (window == null) ...[
          const SizedBox(height: AppDimens.spacingXXS),
          Text("Place & time needs the event's start and end times.", style: hint),
        ],
        if (!canManage) ...[
          const SizedBox(height: AppDimens.spacingXXS),
          Text('Only its host can change these.', style: hint),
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

/// A segment label on one line, a little smaller when it does not fit.
class _Fit extends StatelessWidget {
  final String text;

  const _Fit(this.text);

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
}
