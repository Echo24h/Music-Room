import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:app/core/models/event/event_settings.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/globals/app_router.dart';

/// One row of the Events tab: a calendar leaf with the start day, the name,
/// and when it runs -- "● Live · until 23:00" while it plays. A lock marks a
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

  /// What the subtitle says: for an event running now, whether it is live,
  /// paused, not started yet (the host has not pressed play) or out of songs,
  /// and until when; otherwise when it runs ([dates]).
  static String when(EventSummary event, DateTime now) {
    if (event.phaseAt(now) != EventPhase.current) {
      return dates(event);
    }
    final state = switch (event) {
      // Within its planned times, but the first song has not played: a
      // scheduled event turns live only when the host presses play.
      _ when event.status == 'scheduled' => 'Not started',
      _ when event.status == 'paused' || event.playback == 'paused' => 'Paused',
      _ when event.playback == 'idle' => 'No music',
      _ => 'Live',
    };
    return switch (event.endsAt) {
      // The time alone when it ends today, the day too when it does not.
      final ends? => '$state · until '
          '${DateFormat(DateUtils.isSameDay(ends, now) ? 'HH:mm' : 'd MMM HH:mm').format(ends)}',
      null => state == 'Live' ? 'Live now' : state,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final private = event.visibility == EventVisibility.private;
    final live = event.isPlayingAt(now);
    return ListTile(
      leading: _DateLeaf(start: event.startsAt),
      title: Text(event.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Row(
        children: [
          if (live) ...[
            const Icon(Icons.circle, size: 8, color: Colors.redAccent),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              when(event, now),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: live ? TextStyle(color: theme.colorScheme.onSurface) : null,
            ),
          ),
        ],
      ),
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
