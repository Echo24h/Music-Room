import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:app/aggregates/user/presentation/widgets/profile_button.dart';
import 'package:app/core/router/app_router.dart';

/// The top bar of each tab's first page: the user's profile on the left,
/// settings on the right.
///
/// Each tab page puts it in its own Scaffold rather than MainShell owning one
/// bar for all, so a page pushed inside a tab can have its own bar (with a
/// back arrow) while the tabs stay.
class MainAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MainAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: false,
      titleSpacing: 8,
      title: const Align(alignment: Alignment.centerLeft, child: ProfileButton()),
      actions: [
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          tooltip: 'Settings',
          onPressed: () => context.push(settingsRoute),
        ),
      ],
    );
  }
}
