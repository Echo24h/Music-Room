import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/core/widgets/filter_pills.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/features/event/data/event_source.dart';
import 'package:app/features/event/presentation/stores/my_events_store.dart';
import 'package:app/features/event/presentation/widgets/create_event_sheet.dart';
import 'package:app/features/event/presentation/widgets/event_tile.dart';
import 'package:app/features/home/presentation/widgets/home_section.dart';
import 'package:app/globals/app_router.dart';
import 'package:app/pages/main_app_bar.dart';

/// The Events tab: pills to pick which events to show (Current, Upcoming,
/// Previous), a button to create one, and the list.
///
/// The selected pill is the page's address (`/events?filter=upcoming`), as on
/// the Playlists tab: arriving through the tab bar, which always goes to
/// `/events`, shows Current, and changing pills keeps the loaded events.
///
/// The list holds every event the user may see: theirs, the ones they were
/// invited to, and public ones (GetMusicEvents, ListObjects(can_view)).
class EventsPage extends StatefulWidget {
  final EventFilter filter;

  /// Where "now" is, which sorts events into the pills. A parameter for tests.
  final DateTime Function() now;

  const EventsPage({super.key, this.filter = EventFilter.current, this.now = DateTime.now});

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

  /// There is no "all" to fall back to, so tapping the selected pill does
  /// nothing.
  void _select(EventFilter tapped) {
    if (tapped == widget.filter) {
      return;
    }
    final value = tapped.queryValue;
    context.go(Uri(
      path: eventsRoute,
      queryParameters: value == null ? null : {'filter': value},
    ).toString());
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
          FilterPills(
            values: EventFilter.values,
            selected: widget.filter,
            label: (filter) => filter.label,
            onTap: _select,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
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
                return _EventList(
                  state: state,
                  items: state.data == null ? null : widget.filter.pick(state.data!, now),
                  now: now,
                  empty: switch (widget.filter) {
                    EventFilter.current => 'Nothing is live right now.',
                    EventFilter.upcoming => 'No upcoming events. Create one!',
                    EventFilter.previous => 'Your past events show up here.',
                  },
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

/// The list under the pills, with its loading, error and empty states. Always
/// scrollable, so pull-to-refresh works on an empty or failed list too.
class _EventList extends StatelessWidget {
  final ListState<EventSummary> state;

  /// What to show; null until the first load succeeds.
  final List<EventSummary>? items;
  final DateTime now;
  final String empty;
  final Future<void> Function() onRefresh;

  const _EventList({
    required this.state,
    required this.items,
    required this.now,
    required this.empty,
    required this.onRefresh,
  });

  static const _placeholderHeight = 240.0;

  @override
  Widget build(BuildContext context) {
    final items = this.items;
    final error = state.error;
    final children = <Widget>[
      if (items == null && error != null)
        SectionPlaceholder.error(error, height: _placeholderHeight, onRetry: onRefresh)
      else if (items == null)
        const SectionPlaceholder.loading(height: _placeholderHeight)
      else if (items.isEmpty && error == null)
        SectionPlaceholder.message(empty, height: _placeholderHeight),
      for (final event in items ?? const <EventSummary>[])
        EventTile(event: event, now: now, onReturn: onRefresh),
      // A failed refresh keeps the rows above, which are still valid.
      if (items != null && error != null)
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
