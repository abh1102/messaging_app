import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../controllers/account_api_controller.dart';

class AccountApiPage extends StatelessWidget {
  const AccountApiPage({this.initialTab = 0, super.key});

  final int initialTab;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AccountApiController>();
    return DefaultTabController(
      length: 4,
      initialIndex: initialTab.clamp(0, 3),
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F2EA),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF7F2EA),
          foregroundColor: AppColors.ink,
          title: const Text('Account'),
          actions: [
            IconButton(
              tooltip: 'Log out',
              onPressed: controller.logout,
              icon: const Icon(Icons.logout_outlined),
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: AppColors.ink,
            tabs: [
              Tab(text: 'Profile'),
              Tab(text: 'Privacy'),
              Tab(text: 'Find users'),
              Tab(text: 'Usage'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _ProfileTab(controller: controller),
            _PrivacyTab(controller: controller),
            _SearchTab(controller: controller),
            _UsageTab(controller: controller),
          ],
        ),
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.controller});

  final AccountApiController controller;

  @override
  Widget build(BuildContext context) => _ScrollForm(
    children: [
      _PageActions(
        loadLabel: 'Get profile',
        saveLabel: 'Update profile',
        onLoad: controller.loadProfile,
        onSave: controller.saveProfile,
      ),
      _Field(controller.nameController, 'Name'),
      _Field(controller.usernameController, 'Username'),
      _Field(
        controller.emailController,
        'Email',
        keyboardType: TextInputType.emailAddress,
      ),
      _Field(
        controller.phoneController,
        'Phone',
        keyboardType: TextInputType.phone,
      ),
      _Field(controller.aboutController, 'About', maxLines: 3),
      _Field(controller.genderController, 'Gender'),
      _Field(controller.dobController, 'DOB (DD/MM/YYYY)'),
      _Field(controller.accountTypeController, 'Account type'),
      _Field(
        controller.profilePicController,
        'Profile picture data URI',
        maxLines: 3,
      ),
    ],
  );
}

class _PrivacyTab extends StatelessWidget {
  const _PrivacyTab({required this.controller});

  final AccountApiController controller;

  @override
  Widget build(BuildContext context) => _ScrollForm(
    children: [
      _PageActions(
        loadLabel: 'Get privacy settings',
        saveLabel: 'Update privacy settings',
        onLoad: controller.loadPrivacy,
        onSave: controller.savePrivacy,
      ),
      TextField(
        controller: controller.privacyJsonController,
        minLines: 18,
        maxLines: 28,
        keyboardType: TextInputType.multiline,
        style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
        decoration: const InputDecoration(
          labelText: 'Privacy settings JSON',
          alignLabelWithHint: true,
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    ],
  );
}

class _SearchTab extends StatelessWidget {
  const _SearchTab({required this.controller});

  final AccountApiController controller;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller.searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => controller.search(),
                    decoration: const InputDecoration(
                      labelText: 'Search users',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Search',
                  onPressed: controller.search,
                  icon: const Icon(Icons.search),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller.blockIdController,
                    decoration: const InputDecoration(
                      labelText: 'User ID',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Block user ID',
                  onPressed: () => controller.blockEnteredId(unblock: false),
                  icon: const Icon(Icons.block_outlined),
                ),
                IconButton(
                  tooltip: 'Unblock user ID',
                  onPressed: () => controller.blockEnteredId(unblock: true),
                  icon: const Icon(Icons.lock_open_outlined),
                ),
              ],
            ),
          ],
        ),
      ),
      Expanded(
        child: Obx(() {
          if (controller.isSearching.value) {
            return const Center(child: CircularProgressIndicator());
          }
          if (controller.searchResults.isEmpty) {
            return const Center(
              child: Text('Search results will appear here.'),
            );
          }
          return ListView.separated(
            itemCount: controller.searchResults.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final user = controller.searchResults[index];
              final id = controller.userId(user);
              return ListTile(
                title: Text(controller.userName(user).ifEmpty('Saanbit user')),
                subtitle: Text(controller.userSubtitle(user)),
                trailing: IconButton(
                  tooltip: 'Block user',
                  onPressed: id.isEmpty ? null : () => controller.block(id),
                  icon: const Icon(Icons.block_outlined),
                ),
              );
            },
          );
        }),
      ),
    ],
  );
}

class _UsageTab extends StatelessWidget {
  const _UsageTab({required this.controller});

  final AccountApiController controller;

  @override
  Widget build(BuildContext context) => _ScrollForm(
    children: [
      FilledButton.icon(
        onPressed: controller.loadUsageStats,
        icon: const Icon(Icons.query_stats),
        label: const Text('Get usage stats'),
      ),
      const SizedBox(height: 16),
      Obx(
        () => SelectableText(
          controller.usageStats.value.isEmpty
              ? 'Usage statistics will appear here.'
              : controller.usageStats.value,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
        ),
      ),
    ],
  );
}

class _PageActions extends StatelessWidget {
  const _PageActions({
    required this.loadLabel,
    required this.saveLabel,
    required this.onLoad,
    required this.onSave,
  });

  final String loadLabel;
  final String saveLabel;
  final VoidCallback onLoad;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: OutlinedButton.icon(
          onPressed: onLoad,
          icon: const Icon(Icons.download_outlined),
          label: Text(loadLabel),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: FilledButton.icon(
          onPressed: onSave,
          icon: const Icon(Icons.save_outlined),
          label: Text(saveLabel),
        ),
      ),
    ],
  );
}

class _ScrollForm extends StatelessWidget {
  const _ScrollForm({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      ...children.expand((child) => [child, const SizedBox(height: 12)]),
    ],
  );
}

class _Field extends StatelessWidget {
  const _Field(
    this.controller,
    this.label, {
    this.keyboardType,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: keyboardType,
    maxLines: maxLines,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
      filled: true,
      fillColor: Colors.white,
    ),
  );
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
