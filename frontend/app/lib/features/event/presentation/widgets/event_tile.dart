import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:app/core/models/event/event_settings.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/globals/app_router.dart';

/// One row of the Events tab: a calendar leaf with the start day, the name,
/// and when it runs ("Until 23:00", "20:00 – 23:00 · in 2 h"). A lock marks a
/// private one. Tapping opens the screen for its phase ([eventPathFor]), and
/// [onReturn] runs once back: what happened there (a pause, the last song)
/// changes what the row says.
class EventTile extends StatelessWidget {
  final EventSummary event;

  /// Decides which screen a tap opens, and highlights a live event.
  final DateTime now;
  final VoidCallback? onReturn;

  const EventTile({super.key, required this.event, required this.now, this.onReturn});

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

  /// When an event that has not started runs, for its row: the day is on
  /// the leaf beside it, so only the hours --
  ///  - "20:00 – 23:00", also across midnight ("23:00 – 02:00");
  ///  - "21:00 · 5 days" for one that lasts a day or more;
  ///  - with " · in 20 min" / " · in 3 h" when it starts within a day.
  static String slot(EventSummary event, DateTime now) {
    final starts = event.startsAt;
    final ends = event.endsAt;
    if (starts == null) {
      return 'No date set';
    }
    final time = DateFormat('HH:mm');
    final length = ends?.difference(starts);
    final hours = switch (length) {
      null => time.format(starts),
      final l when l >= const Duration(days: 1) =>
        '${time.format(starts)} · ${l.inDays} ${l.inDays == 1 ? 'day' : 'days'}',
      _ => '${time.format(starts)} – ${time.format(ends!)}',
    };
    final left = starts.difference(now);
    if (left <= Duration.zero || left >= const Duration(days: 1)) {
      return hours;
    }
    final soon = left.inHours == 0 ? '${left.inMinutes.clamp(1, 59)} min' : '${left.inHours} h';
    return '$hours · in $soon';
  }

  /// What the subtitle says: for an event running now, until when -- the
  /// time alone when it ends within a day, the day too for a festival;
  /// otherwise when it runs ([slot]). No playing / paused / no music: the
  /// event's page says what plays.
  static String when(EventSummary event, DateTime now) {
    if (event.phaseAt(now) != EventPhase.current) {
      return slot(event, now);
    }
    final ends = event.endsAt;
    if (ends == null) {
      return 'Now';
    }
    final within = ends.difference(now) < const Duration(days: 1);
    return 'Until ${DateFormat(within ? 'HH:mm' : 'd MMM HH:mm').format(ends)}';
  }

  @override
  Widget build(BuildContext context) {
    final private = event.visibility == EventVisibility.private;
    return ListTile(
      leading: _DateLeaf(start: event.startsAt),
      title: Text(event.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(when(event, now), maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: private ? const Icon(Icons.lock_outline, semanticLabel: 'Private') : null,
      onTap: () async {
        await context.push(eventPathFor(event, now));
        onReturn?.call();
      },
    );
  }
}

/// A 56 px calendar leaf: the start's month over its day, in soft colours (a
/// list of them stays light; the subtitle says what is live). An event icon
/// when there is no start.
class _DateLeaf extends StatelessWidget {
  final DateTime? start;

  const _DateLeaf({required this.start});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final background = scheme.surfaceContainerHighest;
    final foreground = scheme.onSurfaceVariant;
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
