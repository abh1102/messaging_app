import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class CallsPage extends StatelessWidget {
  const CallsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomeTabPlaceholder(
      title: 'Calls',
      icon: Icons.call_outlined,
      message: 'Your recent calls will appear here.',
    );
  }
}

class HomeTabPlaceholder extends StatelessWidget {
  const HomeTabPlaceholder({
    required this.title,
    required this.icon,
    required this.message,
    super.key,
  });

  final String title;
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 29,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 42, color: const Color(0xFF8794A5)),
                const SizedBox(height: 12),
                Text(
                  message,
                  style: const TextStyle(
                    color: Color(0xFF718096),
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
