import 'package:flutter/material.dart';

import 'package:app/core/models/event/event_details.dart';
import 'package:app/core/models/event/event_settings.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/core/widgets/user_avatar.dart';
import 'package:app/features/event/presentation/widgets/event_tile.dart';

// The pieces the info page of an upcoming event and the recap of a past one
// share: the event's header, a grid of numbers, a row of faces.

/// The event's name, when it runs, its description, and who can see it and
/// vote, plus any [badges] the page adds (the recap's "Ended").
class EventHeader extends StatelessWidget {
  final EventSummary event;
  final List<Widget> badges;

  const EventHeader({super.key, required this.event, this.badges = const []});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final description = event.description;
    final private = event.visibility == EventVisibility.private;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(event.name, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(Icons.schedule, size: 16, color: muted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                EventTile.dates(event),
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
            ),
          ],
        ),
        if (description != null) ...[
          const SizedBox(height: 12),
          Text(description, style: theme.textTheme.bodyLarge),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ...badges,
            _InfoChip(
              icon: private ? Icons.lock_outline : Icons.public,
              label: event.visibility.label,
            ),
            _InfoChip(icon: Icons.how_to_vote_outlined, label: voteLicenseLabel(event.voteLicense)),
          ],
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) =>
      Chip(avatar: Icon(icon, size: 18), label: Text(label), visualDensity: VisualDensity.compact);
}

/// One number on a page: big [value], small [label] under it.
class EventStat {
  final IconData icon;
  final String value;
  final String label;

  const EventStat({required this.icon, required this.value, required this.label});
}

/// [stats] two to a row, as tonal tiles.
class EventStatGrid extends StatelessWidget {
  final List<EventStat> stats;

  const EventStatGrid({super.key, required this.stats});

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - _gap) / 2;
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final stat in stats) SizedBox(width: width, child: _StatTile(stat: stat)),
          ],
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  final EventStat stat;

  const _StatTile({required this.stat});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(stat.icon, color: scheme.primary),
          const SizedBox(height: 8),
          Text(stat.value, style: theme.textTheme.headlineSmall),
          Text(
            stat.label,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// The first [max] [members] as overlapping pictures (initials when they have
/// none), and "+N" for the rest. Tapping one calls [onOpen] with them.
class MemberAvatarRow extends StatelessWidget {
  final List<EventMember> members;
  final int max;
  final ValueChanged<EventMember>? onOpen;

  const MemberAvatarRow({super.key, required this.members, this.max = 6, this.onOpen});

  static const _radius = 20.0;
  static const _step = 28.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shown = members.take(max).toList();
    final rest = members.length - shown.length;
    final count = shown.length + (rest > 0 ? 1 : 0);
    return SizedBox(
      height: _radius * 2,
      width: _radius * 2 + (count - 1) * _step,
      child: Stack(
        children: [
          for (final (i, member) in shown.indexed)
            Positioned(
              left: i * _step,
              child: Tooltip(
                message: member.displayName,
                child: GestureDetector(
                  onTap: onOpen == null || member.publicId == null ? null : () => onOpen!(member),
                  child: _Ring(child: UserAvatar(url: member.avatarUrl, name: member.displayName)),
                ),
              ),
            ),
          if (rest > 0)
            Positioned(
              left: shown.length * _step,
              child: _Ring(
                child: CircleAvatar(
                  radius: _radius,
                  backgroundColor: scheme.surfaceContainerHighest,
                  foregroundColor: scheme.onSurfaceVariant,
                  child: Text('+$rest'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A thin ring in the page's colour, so overlapping avatars stay apart.
class _Ring extends StatelessWidget {
  final Widget child;

  const _Ring({required this.child});

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Theme.of(context).colorScheme.surface, width: 2),
        ),
        child: child,
      );
}

/// A section title on the info and recap pages.
class EventSectionTitle extends StatelessWidget {
  final String text;

  const EventSectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 8),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      );
}

/// Why a part of the page is missing, in the muted body colour.
class EventNote extends StatelessWidget {
  final String text;

  const EventNote(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          text,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      );
}

/// The whole page failed: the event itself could not be read.
class EventLoadFailed extends StatelessWidget {
  final Future<void> Function() onRetry;

  const EventLoadFailed({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('This event could not be loaded.'),
          const SizedBox(height: 12),
          FilledButton.tonal(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

/// How long until something, at the grain that matters: "2 d 4 h",
/// "3 h 20 min", "35 min", "less than a minute".
String formatCountdown(Duration left) {
  if (left.inDays > 0) {
    final hours = left.inHours % 24;
    return hours == 0 ? '${left.inDays} d' : '${left.inDays} d $hours h';
  }
  if (left.inHours > 0) {
    final minutes = left.inMinutes % 60;
    return minutes == 0 ? '${left.inHours} h' : '${left.inHours} h $minutes min';
  }
  if (left.inMinutes > 0) {
    return '${left.inMinutes} min';
  }
  return 'less than a minute';
}

/// A length of listening: "45 s", "12 min", "1 h 05 min".
String formatListeningTime(Duration time) {
  if (time.inHours > 0) {
    return '${time.inHours} h ${(time.inMinutes % 60).toString().padLeft(2, '0')} min';
  }
  if (time.inMinutes > 0) {
    return '${time.inMinutes} min';
  }
  return '${time.inSeconds} s';
}

/// "1 song" / "2 songs".
String plural(int count, String one, [String? many]) =>
    '$count ${count == 1 ? one : many ?? '${one}s'}';
