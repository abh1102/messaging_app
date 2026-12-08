import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';

class HomeSectionPage extends StatelessWidget {
  const HomeSectionPage({required this.section, super.key});

  final String section;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        title: Text(section),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.hourglass_empty_rounded,
                size: 42,
                color: Color(0xFF8794A5),
              ),
              const SizedBox(height: 14),
              Text(
                '$section is coming soon',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'This section will be added in a later phase.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF718096), fontSize: 14),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: Get.back,
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back to settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
