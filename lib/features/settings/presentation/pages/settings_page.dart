import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/controllers/home_controller.dart';
import '../../domain/models/settings_section.dart';
import '../controllers/settings_controller.dart';

class SettingsPage extends GetView<SettingsController> {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFF7F2EA),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 19, 18, 0),
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Settings',
                        style: TextStyle(
                          color: AppColors.ink,
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close settings',
                      onPressed: () => Get.find<HomeController>().selectTab(0),
                      icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                TextField(
                  controller: controller.searchController,
                  onChanged: controller.updateSearch,
                  style: const TextStyle(color: AppColors.ink),
                  decoration: InputDecoration(
                    hintText: 'Search settings',
                    hintStyle: const TextStyle(color: Color(0xFF8A9AB1)),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF8293A9),
                      size: 21,
                    ),
                    suffixIcon: Obx(
                      () => controller.searchQuery.value.isEmpty
                          ? const SizedBox.shrink()
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: controller.clearSearch,
                              icon: const Icon(Icons.close, size: 19),
                            ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Color(0xFFE6E8EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: AppColors.gold),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _ProfileCard(
                  onTap: () {
                    final account = controller.sectionForKey('account');
                    if (account != null) controller.openSection(account);
                  },
                ),
                const SizedBox(height: 15),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              final sections = controller.filteredSections;
              if (sections.isEmpty) {
                return const Center(
                  child: Text(
                    'No settings found',
                    style: TextStyle(color: Color(0xFF718096)),
                  ),
                );
              }
              return ListView.builder(
                key: const ValueKey('settingsSectionsList'),
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 18),
                itemCount: sections.length,
                itemBuilder: (context, index) {
                  final section = sections[index];
                  return _SettingsRow(
                    section: section,
                    selected:
                        section.key == 'account' &&
                        controller.searchQuery.value.isEmpty,
                    onTap: () => controller.openSection(section),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 88,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFD4AD7C), width: 1.2),
          ),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFE6D2B7),
                        width: 3,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'a',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 17,
                      height: 17,
                      decoration: BoxDecoration(
                        color: const Color(0xFF05B879),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              const Text(
                'abhi',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 7),
              const Icon(
                Icons.verified_user_outlined,
                size: 17,
                color: AppColors.gold,
              ),
              const Spacer(),
              const Icon(Icons.chevron_right, color: Color(0xFF8A96A5)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.section,
    required this.selected,
    required this.onTap,
  });

  final SettingsSection section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? const Color(0xFFC8A575)
        : const Color(0xFF252A31);
    final background = selected ? const Color(0xFFF1E7D9) : Colors.transparent;

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: SizedBox(
            height: 69,
            child: Row(
              children: [
                const SizedBox(width: 18),
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFFE9DCC9)
                        : const Color(0xFFF0ECE6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(section.icon, color: foreground, size: 21),
                ),
                const SizedBox(width: 17),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        section.title,
                        style: TextStyle(
                          color: foreground,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        section.subtitle,
                        style: const TextStyle(
                          color: Color(0xFF879AB5),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
