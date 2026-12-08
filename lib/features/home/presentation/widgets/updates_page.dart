import 'package:flutter/material.dart';

import 'calls_page.dart';

class UpdatesPage extends StatelessWidget {
  const UpdatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomeTabPlaceholder(
      title: 'Updates',
      icon: Icons.circle_outlined,
      message: 'New updates from your contacts will appear here.',
    );
  }
}
