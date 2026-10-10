import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:app/core/models/event/event_settings.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/router/app_router.dart';

/// One row of the Events tab: a calendar leaf with the start day, the name,
/// when it runs and who can see it. Tapping opens the screen for its phase
/// ([eventPathFor]).
class EventTile extends StatelessWidget {
  final EventSummary event;

  /// Decides which screen a tap opens, and highlights a live event.
  final DateTime now;

  const EventTile({super.key, required this.event, required this.now});

  /// When [event] runs, in the user's time zone:
  ///  - "Sat 15 Oct · 20:00 – 23:00" within a day;
  ///  - "15 Oct 20:00 – 16 Oct 02:00" across midnight;
  ///  - "No date set" for an event created before the app sent times.
  static String dates(EventSummary event) {
    final starts = event.startsAt;
    final ends = event.endsAt;
    if (starts == null) {
      return 'No date set';
    }
    final day = DateFormat('EEE d MMM');
    final time = DateFormat('HH:mm');
    if (ends == null) {
      return '${day.format(starts)} · ${time.format(starts)}';
    }
    if (DateUtils.isSameDay(starts, ends)) {
      return '${day.format(starts)} · ${time.format(starts)} – ${time.format(ends)}';
    }
    final full = DateFormat('d MMM HH:mm');
    return '${full.format(starts)} – ${full.format(ends)}';
  }

  @override
  Widget build(BuildContext context) {
    final private = event.visibility == EventVisibility.private;
    return ListTile(
      leading: _DateLeaf(
        start: event.startsAt,
        live: event.phaseAt(now) == EventPhase.current,
      ),
      title: Text(event.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text('${dates(event)} · ${event.visibility.label}'),
      trailing: private ? const Icon(Icons.lock_outline, semanticLabel: 'Private') : null,
      onTap: () => context.push(eventPathFor(event, now)),
    );
  }
}

/// A 56 px calendar leaf: the start's month over its day, in the primary
/// colour while the event is live. An event icon when there is no start.
class _DateLeaf extends StatelessWidget {
  final DateTime? start;
  final bool live;

  const _DateLeaf({required this.start, required this.live});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final background = live ? scheme.primary : scheme.surfaceContainerHighest;
    final foreground = live ? scheme.onPrimary : scheme.onSurfaceVariant;
    final start = this.start;
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(8)),
      child: start == null
          ? Icon(Icons.event, color: foreground)
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  DateFormat('MMM').format(start).toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(color: foreground),
                ),
                Text(
                  '${start.day}',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(color: foreground, fontWeight: FontWeight.bold, height: 1.1),
                ),
              ],
            ),
    );
  }
}
