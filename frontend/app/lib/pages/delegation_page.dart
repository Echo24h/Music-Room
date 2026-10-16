import 'package:flutter/material.dart';

/// Who may control the music on this account's devices (subject §4, control
/// delegation), opened from the top bar of each tab.
///
/// Not built yet: it will use GrantDeviceControl, ListDeviceControlLicenses
/// and RevokeDeviceControl (docs/todo.md §4).
class DelegationPage extends StatelessWidget {
  const DelegationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Delegation'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Icon(Icons.speaker_group_rounded, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text('Device-specific permissions', style: theme.textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'To implement.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
