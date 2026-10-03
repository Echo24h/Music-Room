import 'package:flutter/material.dart';

import 'package:app/core/widgets/coming_soon.dart';
import 'package:app/pages/main_app_bar.dart';

/// The Player tab. A placeholder for now.
class PlayerPage extends StatelessWidget {
  const PlayerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: MainAppBar(),
      body: ComingSoon(icon: Icons.play_circle, title: 'Player'),
    );
  }
}
