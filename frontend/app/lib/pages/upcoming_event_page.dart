import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:app/core/models/event/event_details.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/models/event/event_settings.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/core/widgets/user_avatar.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/features/event/data/event_source.dart';
import 'package:app/features/event/presentation/stores/upcoming_event_store.dart';
import 'package:app/features/event/presentation/widgets/event_info.dart';
import 'package:app/features/event/presentation/widgets/up_next_list.dart';
import 'package:app/globals/app_router.dart';

/// The info page of an event that has not started (`/events/:id`, which
/// [eventPathFor] opens for an upcoming event): when it starts, who hosts it
/// and who is invited, and the songs lined up so far. Read-only.
class UpcomingEventPage extends StatefulWidget {
  final String publicId;

  /// A parameter for tests: the countdown runs on it.
  final DateTime Function() now;

  const UpcomingEventPage({super.key, required this.publicId, this.now = DateTime.now});

  @override
  State<UpcomingEventPage> createState() => _UpcomingEventPageState();
}

class _UpcomingEventPageState extends State<UpcomingEventPage> {
  late final UpcomingEventStore _store;

  /// Moves the countdown on, and notices when the event starts while the
  /// page is open.
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    // The router only lets a signed-in user reach this page.
    final user = (context.read<SessionStore>().state.value as SignedIn).user;
    _store = UpcomingEventStore(context.read<EventInfoApi>(), widget.publicId, user.publicId)
      ..start();
    _tick = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    _store.stop();
    super.dispose();
  }

  /// Who can find it, who can vote, its people. Closes this page too when the
  /// event was deleted there.
  Future<void> _openSettings() async {
    final deleted = await context.push<bool>(eventSettingsPath(widget.publicId));
    if ((deleted ?? false) && mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ValueListenableBuilder(
          valueListenable: _store.event,
          builder: (context, state, _) => Text(state.data?.name ?? 'Event'),
        ),
        actions: [
          IconButton(
            tooltip: 'Event settings',
            icon: const Icon(Icons.tune),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: _store.event,
        builder: (context, state, _) {
          final event = state.data;
          if (event == null) {
            return state.hasError
                ? EventLoadFailed(onRetry: _store.refresh)
                : const Center(child: CircularProgressIndicator());
          }
          return RefreshIndicator(
            onRefresh: _store.refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                EventHeader(event: event),
                const SizedBox(height: 16),
                _Countdown(event: event, now: widget.now()),
                const SizedBox(height: 16),
                ListenableBuilder(
                  listenable: Listenable.merge([_store.members, _store.queue]),
                  builder: (context, _) => _Stats(
                    members: _store.members.value.data,
                    queue: _store.queue.value.data,
                  ),
                ),
                ValueListenableBuilder(
                  valueListenable: _store.members,
                  builder: (context, state, _) => _People(state: state, event: event),
                ),
                const EventSectionTitle('Lined up so far'),
                ValueListenableBuilder(
                  valueListenable: _store.queue,
                  builder: (context, state, _) => _LinedUp(state: state),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// When it starts. The page can stay open past that, or have been opened
/// from a list read a while ago, so it also offers the screen the event's
/// phase now calls for.
class _Countdown extends StatelessWidget {
  final EventSummary event;
  final DateTime now;

  const _Countdown({required this.event, required this.now});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final starts = event.startsAt;
    final (String title, String? subtitle, Widget? action) = switch (event.phaseAt(now)) {
      EventPhase.upcoming => starts == null
          ? ('No start time set', null, null)
          : ('Starts in ${formatCountdown(starts.difference(now))}', null, null),
      EventPhase.current => (
          'It has started',
          'The music is on.',
          FilledButton.icon(
            icon: const Icon(Icons.play_arrow),
            label: const Text('Join now'),
            onPressed: () => context.pushReplacement(eventLivePath(event.publicId)),
          ),
        ),
      EventPhase.past => (
          'This event is over',
          null,
          FilledButton.tonalIcon(
            icon: const Icon(Icons.history),
            label: const Text('See the recap'),
            onPressed: () => context.pushReplacement(eventRecapPath(event.publicId)),
          ),
        ),
    };
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(Icons.hourglass_top, size: 32, color: scheme.onPrimaryContainer),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(color: scheme.onPrimaryContainer),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onPrimaryContainer),
                  ),
                if (action != null) ...[const SizedBox(height: 12), action],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Invited, lined up, votes so far; a dash for a part not loaded.
class _Stats extends StatelessWidget {
  final List<EventMember>? members;
  final List<QueueEntry>? queue;

  const _Stats({required this.members, required this.queue});

  @override
  Widget build(BuildContext context) {
    final guests = members?.where((m) => !m.isHost).length;
    final songs = queue?.length;
    final votes = queue?.fold<int>(0, (total, entry) => total + entry.voteCount);
    return EventStatGrid(
      stats: [
        EventStat(
          icon: Icons.group_outlined,
          value: guests?.toString() ?? '–',
          label: guests == 1 ? 'person invited' : 'people invited',
        ),
        EventStat(
          icon: Icons.queue_music,
          value: songs?.toString() ?? '–',
          label: songs == 1 ? 'song lined up' : 'songs lined up',
        ),
        EventStat(
          icon: Icons.thumb_up_alt_outlined,
          value: votes?.toString() ?? '–',
          label: votes == 1 ? 'vote so far' : 'votes so far',
        ),
      ],
    );
  }
}

/// The host, then the guests.
class _People extends StatelessWidget {
  final ListState<EventMember> state;
  final EventSummary event;

  const _People({required this.state, required this.event});

  @override
  Widget build(BuildContext context) {
    final members = state.data;
    if (members == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EventSectionTitle('Who is coming'),
          state.hasError
              ? const EventNote('The guest list could not be loaded. Pull to retry.')
              : const Center(child: CircularProgressIndicator()),
        ],
      );
    }
    final host = members.where((m) => m.isHost).firstOrNull;
    final guests = members.where((m) => !m.isHost).toList();
    void open(EventMember member) {
      final id = member.publicId;
      if (id != null) {
        context.push(userPath(id));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (host != null) ...[
          const EventSectionTitle('Host'),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: UserAvatar(url: host.avatarUrl, name: host.displayName),
            title: Text(host.displayName),
            subtitle: const Text('Hosting'),
            onTap: host.publicId == null ? null : () => open(host),
          ),
        ],
        const EventSectionTitle('Who is coming'),
        if (guests.isEmpty)
          EventNote(event.visibility == EventVisibility.private
              ? 'No one invited yet.'
              : 'No one invited yet. It is public: anyone can join in.')
        else ...[
          MemberAvatarRow(members: guests, onOpen: open),
          const SizedBox(height: 8),
          EventNote(guests.map((m) => m.displayName).join(', ')),
        ],
      ],
    );
  }
}

/// The queue as it stands, read-only.
class _LinedUp extends StatelessWidget {
  final ListState<QueueEntry> state;

  const _LinedUp({required this.state});

  @override
  Widget build(BuildContext context) {
    final entries = state.data;
    if (entries == null) {
      return state.hasError
          ? const EventNote('The songs could not be loaded. Pull to retry.')
          : const Center(child: CircularProgressIndicator());
    }
    if (entries.isEmpty) {
      return const EventNote('No songs lined up yet.');
    }
    return Column(children: [for (final entry in entries) UpNextTile(entry: entry)]);
  }
}
