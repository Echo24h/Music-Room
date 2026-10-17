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
import 'package:app/pages/main_shell.dart';

/// The Events tab: two pills (Current, Upcoming), a button to create an
/// event, and the list under the selected pill. Ended events are not shown.
///
/// The list holds every event the user may see: theirs, the ones they were
/// invited to, and public ones (GetMusicEvents, ListObjects(can_view)).
class EventsPage extends StatefulWidget {
  /// Where "now" is, which sorts events into the pills. A parameter for
  /// tests.
  final DateTime Function() now;

  const EventsPage({super.key, this.now = DateTime.now});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> with ReloadWhenShown<EventsPage> {
  late final MyEventsStore _store;
  var _filter = EventFilter.current;

  /// The list's pull-to-refresh, which the top bar's button runs.
  final _refresh = GlobalKey<RefreshIndicatorState>();

  @override
  void initState() {
    super.initState();
    // The router only lets a signed-in user reach the tabs.
    final user = (context.read<SessionStore>().state.value as SignedIn).user;
    _store = MyEventsStore(context.read<EventApi>(), user.publicId)..start();
    // Back on the tab, what changed elsewhere shows: an event ended from
    // Home, one the user was invited to. The pill stays.
    watchTab();
  }

  @override
  int get tabIndex => 2;

  @override
  void onShownAgain() => _store.reload();

  @override
  void dispose() {
    _store.stop();
    super.dispose();
  }

  /// Opens the new event's screen once created.
  Future<void> _create() async {
    final created = await showCreateEventSheet(context, _store.create, now: widget.now);
    if (created != null && mounted) {
      context.push(eventPath(created.publicId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MainAppBar(onRefresh: () => _refresh.currentState?.show()),
      body: Column(
        children: [
          FilterPills(
            values: EventFilter.values,
            selected: _filter,
            label: (filter) => filter.label,
            onTap: (filter) => setState(() => _filter = filter),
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
                final events = state.data;
                return _EventList(
                  refreshKey: _refresh,
                  state: state,
                  items: events == null ? null : _filter.pick(events, now),
                  now: now,
                  empty: switch (_filter) {
                    EventFilter.current => 'Nothing is happening right now.',
                    EventFilter.upcoming => 'No upcoming events. Create one!',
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
  final Key refreshKey;
  final ListState<EventSummary> state;

  /// What to show; null until the first load succeeds.
  final List<EventSummary>? items;
  final DateTime now;
  final String empty;
  final Future<void> Function() onRefresh;

  const _EventList({
    required this.refreshKey,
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
      key: refreshKey,
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        children: children,
      ),
    );
  }
}
