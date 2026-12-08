import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../domain/models/settings_section.dart';

class SettingsController extends GetxController {
  final searchController = TextEditingController();
  final searchQuery = ''.obs;

  List<SettingsSection> get filteredSections {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return SettingsSection.items;

    return SettingsSection.items.where((section) {
      return section.title.toLowerCase().contains(query) ||
          section.subtitle.toLowerCase().contains(query);
    }).toList();
  }

  SettingsSection? sectionForKey(String key) {
    for (final section in SettingsSection.items) {
      if (section.key == key) return section;
    }
    return null;
  }

  void updateSearch(String value) {
    searchQuery.value = value;
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  void openSection(SettingsSection section) {
    Get.toNamed(AppRoutes.setting(section.key));
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
