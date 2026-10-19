import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:app/core/widgets/entity_badges.dart';
import 'package:app/core/widgets/inline_loader.dart';
import 'package:app/core/widgets/section_header.dart';
import 'package:app/core/widgets/user_tile.dart';
import 'package:app/globals/app_router.dart';

/// The standard members list displayed in event and playlist settings pages.
class SettingsMembersSection<T> extends StatelessWidget {
  final List<T>? members;
  final bool hasError;
  final String currentUserId;
  final bool canInvite;
  final VoidCallback? onInvite;
  final String Function(T member) displayName;
  final String? Function(T member) avatarUrl;
  final String? Function(T member) publicId;
  final String Function(T member) roleLabel;

  const SettingsMembersSection({
    super.key,
    required this.members,
    required this.hasError,
    required this.currentUserId,
    required this.canInvite,
    required this.onInvite,
    required this.displayName,
    required this.avatarUrl,
    required this.publicId,
    required this.roleLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hint = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final members = this.members;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          padding: EdgeInsets.zero,
          title: 'Invited people',
          count: members?.length,
          trailing: canInvite
              ? TextButton.icon(
                  onPressed: onInvite,
                  icon: const Icon(Icons.person_add_alt_1_outlined),
                  label: const Text('Invite'),
                )
              : null,
        ),
        if (members == null)
          InlineLoader(hasError: hasError)
        else
          for (final member in members)
            UserTile(
              contentPadding: EdgeInsets.zero,
              avatarUrl: avatarUrl(member),
              name: publicId(member) == currentUserId
                  ? '${displayName(member)} (you)'
                  : displayName(member),
              onTap: publicId(member) == currentUserId || publicId(member) == null
                  ? null
                  : () => context.push(userPath(publicId(member)!)),
              trailing: EntityBadge(
                label: roleLabel(member),
                textStyle: hint,
              ),
            ),
      ],
    );
  }
}
