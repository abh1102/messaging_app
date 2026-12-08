import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../../presentation/controllers/settings_controller.dart';

class SettingsDetailPage extends StatelessWidget {
  const SettingsDetailPage({required this.sectionKey, super.key});

  final String sectionKey;

  @override
  Widget build(BuildContext context) {
    final section = Get.find<SettingsController>().sectionForKey(sectionKey);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F2EA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F2EA),
        foregroundColor: AppColors.ink,
        title: Text(section?.title ?? 'Settings'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                section?.icon ?? Icons.settings_outlined,
                size: 42,
                color: AppColors.gold,
              ),
              const SizedBox(height: 14),
              Text(
                section?.subtitle ?? 'Settings',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'These settings will be added in a later phase.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF718096), fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
