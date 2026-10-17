import 'package:flutter/material.dart';

export 'package:app/core/widgets/section_placeholder.dart';

/// A titled block of the Home tab, with a "See all" link to the tab that
/// holds the rest when [onSeeAll] is set.
class HomeSection extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;
  final Widget child;

  const HomeSection({super.key, required this.title, required this.child, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 10),
            child: Row(
              children: [
                Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
                if (onSeeAll case final onSeeAll?)
                  TextButton(onPressed: onSeeAll, child: const Text('See all')),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}
