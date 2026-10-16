import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/features/event/data/event_source.dart';
import 'package:app/features/event/presentation/stores/my_events_store.dart';
import 'package:app/features/event/presentation/widgets/create_event_sheet.dart';
import 'package:app/features/event/presentation/widgets/event_tile.dart';
import 'package:app/features/home/presentation/widgets/home_section.dart';
import 'package:app/globals/app_router.dart';
import 'package:app/pages/main_app_bar.dart';

/// The Events tab: a button to create one, then one list in two parts, what
/// is happening now and what is coming up. Ended events are not shown.
///
/// The list holds every event the user may see: theirs, the ones they were
/// invited to, and public ones (GetMusicEvents, ListObjects(can_view)).
class EventsPage extends StatefulWidget {
  /// Where "now" is, which sorts events into the two parts. A parameter for
  /// tests.
  final DateTime Function() now;

  const EventsPage({super.key, this.now = DateTime.now});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  late final MyEventsStore _store;

  @override
  void initState() {
    super.initState();
    // The router only lets a signed-in user reach the tabs.
    final user = (context.read<SessionStore>().state.value as SignedIn).user;
    _store = MyEventsStore(context.read<EventApi>(), user.publicId)..start();
  }

  @override
  void dispose() {
    _store.stop();
    super.dispose();
  }

  /// Opens the new event's screen once created: its info page, or the live
  /// screen for an event that starts now.
  Future<void> _create() async {
    final created = await showCreateEventSheet(context, _store.create, now: widget.now);
    if (created != null && mounted) {
      context.push(eventPathFor(created, widget.now()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: _create,
                icon: const Icon(Icons.add),
                label: const Text('Create event'),
              ),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: _store.events,
              builder: (context, state, _) {
                final now = widget.now();
                final events = state.data;
                return _EventList(
                  state: state,
                  sections: events == null
                      ? null
                      : [for (final part in EventFilter.values) (part, part.pick(events, now))],
                  now: now,
                  onRefresh: _store.reload,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The two parts, each under its title, with the loading, error and empty
/// states. A part with nothing in it is left out; with nothing at all, one
/// line says so. Always scrollable, so pull-to-refresh works on an empty or
/// failed list too.
class _EventList extends StatelessWidget {
  final ListState<EventSummary> state;

  /// Each part and its events; null until the first load succeeds.
  final List<(EventFilter, List<EventSummary>)>? sections;
  final DateTime now;
  final Future<void> Function() onRefresh;

  const _EventList({
    required this.state,
    required this.sections,
    required this.now,
    required this.onRefresh,
  });

  static const _placeholderHeight = 240.0;

  @override
  Widget build(BuildContext context) {
    final sections = this.sections;
    final error = state.error;
    final shown = [
      for (final (part, events) in sections ?? const <(EventFilter, List<EventSummary>)>[])
        if (events.isNotEmpty) (part, events),
    ];
    final theme = Theme.of(context);
    final children = <Widget>[
      if (sections == null && error != null)
        SectionPlaceholder.error(error, height: _placeholderHeight, onRetry: onRefresh)
      else if (sections == null)
        const SectionPlaceholder.loading(height: _placeholderHeight)
      else if (shown.isEmpty && error == null)
        const SectionPlaceholder.message('No events yet. Create one!',
            height: _placeholderHeight),
      for (final (part, events) in shown) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(part.label, style: theme.textTheme.titleMedium),
        ),
        for (final event in events) EventTile(event: event, now: now, onReturn: onRefresh),
      ],
      // A failed refresh keeps the rows above, which are still valid.
      if (sections != null && error != null)
        SectionPlaceholder.error(error, height: 96, onRetry: onRefresh),
    ];
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        children: children,
      ),
    );
  }
}
