import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../controllers/group_settings_controller.dart';
import '../widgets/chat_dialog_style.dart';

class GroupSettingsPage extends GetView<GroupSettingsController> {
  const GroupSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F2EA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Group settings',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: Obx(() {
        final busy = controller.isBusy.value;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 36),
          children: [
            const _SectionTitle('Group info'),
            TextField(
              controller: controller.nameController,
              style: const TextStyle(color: AppColors.ink),
              decoration: _fieldDecoration('Group name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.descriptionController,
              maxLines: 3,
              style: const TextStyle(color: AppColors.ink),
              decoration: _fieldDecoration('Description'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.timerController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.ink),
              decoration: _fieldDecoration('Disappearing timer (seconds)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.iconController,
              maxLines: 2,
              style: const TextStyle(color: AppColors.ink),
              decoration: _fieldDecoration('Group icon URL or data URI'),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: busy ? null : controller.updateGroup,
              icon: const Icon(Icons.save_outlined, size: 19),
              label: const Text('Save group details'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.muted,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const _SectionTitle('Permissions'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFEDE7DD)),
              ),
              child: Column(
                children: [
                  for (final entry
                      in GroupSettingsController.permissionLabels.entries)
                    SwitchListTile(
                      title: Text(
                        entry.value,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 14,
                        ),
                      ),
                      value: controller.permissions[entry.key] ?? false,
                      activeThumbColor: const Color(0xFF8C672C),
                      onChanged: (value) =>
                          controller.togglePermission(entry.key, value),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const _SectionTitle('Add members'),
            TextField(
              controller: controller.addMembersController,
              maxLines: 2,
              style: const TextStyle(color: AppColors.ink),
              decoration: _fieldDecoration(
                'Usernames (comma or new line separated)',
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFEDE7DD)),
              ),
              child: SwitchListTile(
                title: const Text(
                  'Allow reading old messages',
                  style: TextStyle(color: AppColors.ink, fontSize: 14),
                ),
                value: controller.allowReadOldMessages.value,
                activeThumbColor: const Color(0xFF8C672C),
                onChanged: (value) =>
                    controller.allowReadOldMessages.value = value,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: busy ? null : controller.addMembers,
              icon: const Icon(Icons.person_add_alt_1_outlined, size: 19),
              label: const Text('Add members'),
              style: _outlinedStyle,
            ),
            const SizedBox(height: 24),
            const _SectionTitle('Member actions'),
            TextField(
              controller: controller.memberIdController,
              style: const TextStyle(color: AppColors.ink),
              decoration: _fieldDecoration('Member user ID'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : controller.removeMember,
                    icon: const Icon(Icons.person_remove_outlined, size: 18),
                    label: const Text('Remove'),
                    style: _outlinedStyle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : controller.makeAdmin,
                    icon: const Icon(
                      Icons.admin_panel_settings_outlined,
                      size: 18,
                    ),
                    label: const Text('Make admin'),
                    style: _outlinedStyle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: busy ? null : controller.dismissAdmin,
              icon: const Icon(Icons.remove_moderator_outlined, size: 18),
              label: const Text('Dismiss admin'),
              style: _outlinedStyle,
            ),
            const SizedBox(height: 28),
            const _SectionTitle('Leave group'),
            OutlinedButton.icon(
              onPressed: busy ? null : () => _confirmLeave(context),
              icon: const Icon(Icons.logout_rounded, size: 19),
              label: const Text('Leave group'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFB3261E),
                side: const BorderSide(color: Color(0xFFE0B4B0)),
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Future<void> _confirmLeave(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => chatDialogThemeChild(
        dialogContext,
        AlertDialog(
          backgroundColor: Colors.white,
          title: const Text(
            'Leave group',
            style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w700),
          ),
          content: const Text(
            'You will stop receiving messages from this group.',
            style: TextStyle(color: Color(0xFF526176)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFB3261E),
                foregroundColor: Colors.white,
              ),
              child: const Text('Leave'),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true) await controller.leaveGroup();
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      title,
      style: const TextStyle(
        color: AppColors.ink,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

InputDecoration _fieldDecoration(String label) => InputDecoration(
  labelText: label,
  alignLabelWithHint: true,
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: Color(0xFFE4DED4)),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: AppColors.gold),
  ),
  filled: true,
  fillColor: Colors.white,
);

final ButtonStyle _outlinedStyle = OutlinedButton.styleFrom(
  foregroundColor: AppColors.ink,
  side: const BorderSide(color: Color(0xFFD8C3A6)),
  minimumSize: const Size.fromHeight(44),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
);
