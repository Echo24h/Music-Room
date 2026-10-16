import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:app/core/models/event/event_settings.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/features/event/presentation/widgets/event_tile.dart';
import 'package:app/globals/app_router.dart';

/// The Home events carousel. It opens on what is happening now; swiping right
/// goes back through past events, swiping left forward through upcoming ones.
///
/// With nothing happening, the middle card says so, so the directions mean
/// the same thing either way. The neighbouring cards peek in at the edges to
/// show there is more to swipe.
class EventCarousel extends StatefulWidget {
  final EventTimeline timeline;

  /// Used to word the dates ("Starts 15 Oct · 20:00"). A parameter for tests.
  final DateTime Function() now;

  /// Runs once back from an event: what happened there (a pause, the last
  /// song) changes what its card says.
  final VoidCallback? onReturn;

  static const height = 180.0;

  const EventCarousel({
    super.key,
    required this.timeline,
    this.now = DateTime.now,
    this.onReturn,
  });

  @override
  State<EventCarousel> createState() => _EventCarouselState();
}

class _EventCarouselState extends State<EventCarousel> {
  late PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = _controllerFor(widget.timeline);
  }

  @override
  void didUpdateWidget(EventCarousel old) {
    super.didUpdateWidget(old);
    // A refresh can change what is "now": open on it again.
    if (old.timeline != widget.timeline) {
      _controller.dispose();
      _controller = _controllerFor(widget.timeline);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static PageController _controllerFor(EventTimeline timeline) =>
      PageController(viewportFraction: 0.88, initialPage: timeline.past.length);

  @override
  Widget build(BuildContext context) {
    final timeline = widget.timeline;
    final cards = <Widget>[
      for (final event in timeline.past)
        _EventCard(event: event, now: widget.now, onReturn: widget.onReturn),
      if (timeline.current.isEmpty)
        const _NothingLiveCard()
      else
        for (final event in timeline.current)
          _EventCard(event: event, now: widget.now, onReturn: widget.onReturn),
      for (final event in timeline.upcoming)
        _EventCard(event: event, now: widget.now, onReturn: widget.onReturn),
    ];
    return SizedBox(
      height: EventCarousel.height,
      child: PageView(controller: _controller, children: cards),
    );
  }
}

class _EventCard extends StatelessWidget {
  final EventSummary event;
  final DateTime Function() now;

  final VoidCallback? onReturn;

  const _EventCard({required this.event, required this.now, this.onReturn});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final phase = event.phaseAt(now());
    final (start, end) = switch (phase) {
      EventPhase.current => (scheme.primary, scheme.tertiary),
      EventPhase.upcoming => (scheme.secondary, scheme.primary),
      EventPhase.past => (scheme.outline, scheme.onSurfaceVariant),
    };
    // White on every gradient: they are all mid-to-dark in both themes.
    const onCard = Colors.white;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Card(
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: () async {
            await context.push(eventPathFor(event, now()));
            onReturn?.call();
          },
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [start, end],
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _PhaseChip(
                      label: _label(phase),
                      live: event.isPlayingAt(now()),
                    ),
                    const Spacer(),
                    if (event.visibility == EventVisibility.private)
                      const Icon(Icons.lock_outline,
                          color: onCard, size: 20, semanticLabel: 'Private'),
                  ],
                ),
                const Spacer(),
                Text(
                  event.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(color: onCard, fontWeight: FontWeight.bold),
                ),
                if (event.description case final description?)
                  Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(color: onCard),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _label(EventPhase phase) {
    final format = DateFormat('d MMM · HH:mm');
    return switch (phase) {
      // Same words as the Events list: "Live · until 23:00", "Paused".
      EventPhase.current => EventTile.when(event, now()),
      EventPhase.past => switch (event.endsAt ?? event.startsAt) {
          final at? => 'Ended ${DateFormat('d MMM').format(at)}',
          null => 'Ended',
        },
      EventPhase.upcoming => switch (event.startsAt) {
          final at? => 'Starts ${format.format(at)}',
          null => 'Upcoming',
        },
    };
  }
}

class _PhaseChip extends StatelessWidget {
  final String label;
  final bool live;

  const _PhaseChip({required this.label, required this.live});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (live) ...[
            const Icon(Icons.circle, size: 8, color: Colors.redAccent),
            const SizedBox(width: 6),
          ],
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// The middle card when no event is happening.
class _NothingLiveCard extends StatelessWidget {
  const _NothingLiveCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Card(
        margin: EdgeInsets.zero,
        color: theme.colorScheme.surfaceContainerHighest,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.event_available, size: 36, color: theme.colorScheme.outline),
                const SizedBox(height: 8),
                Text('Nothing live right now', style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'Swipe for past and upcoming events',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
