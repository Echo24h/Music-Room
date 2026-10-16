import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:app/features/user/presentation/widgets/profile_button.dart';
import 'package:app/globals/app_router.dart';

/// The top bar of each tab's first page: the user's profile on the left,
/// delegation (who may control the music) on the right.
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
          icon: const Icon(Icons.devices_rounded),
          tooltip: 'Delegation',
          onPressed: () => context.push(delegationRoute),
        ),
      ],
    );
  }
}
