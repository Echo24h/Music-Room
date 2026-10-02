import 'package:flutter/material.dart';

/// The app's name over its icon tile. There are no logo assets yet, so the
/// tile is the rounded primary-container square the first login page used.
class AppWordmark extends StatelessWidget {
  /// Optional line under the name ("Create your account", ...).
  final String? subtitle;

  const AppWordmark({super.key, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(Icons.music_note_rounded, size: 44, color: colorScheme.onPrimaryContainer),
        ),
        const SizedBox(height: 16),
        Text(
          'music-room',
          style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
