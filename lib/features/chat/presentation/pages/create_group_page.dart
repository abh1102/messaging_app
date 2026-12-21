
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../controllers/create_group_controller.dart';

class CreateGroupPage extends GetView<CreateGroupController> {
  const CreateGroupPage({super.key});

  static const Color _background = Color(0xFFF8F7F4);
  static const Color _gold = Color(0xFF9B7540);
  static const Color _border = Color(0xFFECE8E1);
  static const Color _muted = Color(0xFF88847D);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: AppColors.ink,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Create group',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
        centerTitle: false,
      ),
      body: Obx(
            () => ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            // Header
            _buildHeader(),

            const SizedBox(height: 28),

            // Group Details
            _sectionTitle('GROUP DETAILS', 'Set up your new community'),

            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: _cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTextField(
                    controller: controller.nameController,
                    label: 'Group name',
                    hint: 'e.g. Weekend Squad',
                    icon: Icons.group_outlined,
                    maxLines: 1,
                  ),

                  const SizedBox(height: 20),

                  _buildTextField(
                    controller: controller.participantsController,
                    label: 'Add participants',
                    hint: 'Enter usernames separated by commas',
                    icon: Icons.person_add_alt_1_outlined,
                    maxLines: 3,
                  ),

                  const SizedBox(height: 8),

                  const Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 14,
                        color: _muted,
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'You can add multiple usernames.',
                          style: TextStyle(
                            fontSize: 12,
                            color: _muted,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  _buildTextField(
                    controller: controller.iconController,
                    label: 'Group image',
                    hint: 'Paste image URL or data URI',
                    icon: Icons.image_outlined,
                    maxLines: 2,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Permissions
            _sectionTitle(
              'GROUP PERMISSIONS',
              'Choose what members can do',
            ),

            const SizedBox(height: 14),

            Container(
              decoration: _cardDecoration(),
              child: Column(
                children: [
                  for (int i = 0;
                  i < CreateGroupController.permissionLabels.length;
                  i++) ...[
                    Builder(
                      builder: (context) {
                        final entry = CreateGroupController
                            .permissionLabels.entries
                            .elementAt(i);

                        return _permissionTile(
                          title: entry.value,
                          value: controller.permissions[entry.key] ?? false,
                          onChanged: (value) {
                            controller.togglePermission(entry.key, value);
                          },
                        );
                      },
                    ),

                    if (i !=
                        CreateGroupController.permissionLabels.length - 1)
                      const Divider(
                        height: 1,
                        indent: 18,
                        endIndent: 18,
                        color: _border,
                      ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Create Button
            SizedBox(
              height: 54,
              child: FilledButton.icon(
                onPressed: controller.isSubmitting.value
                    ? null
                    : controller.submit,
                icon: controller.isSubmitting.value
                    ? const SizedBox(
                  height: 19,
                  width: 19,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(
                  Icons.group_add_outlined,
                  size: 20,
                ),
                label: Text(
                  controller.isSubmitting.value
                      ? 'Creating group...'
                      : 'Create group',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.ink,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.muted,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
              ),
            ),

            const SizedBox(height: 14),

            const Center(
              child: Text(
                'You can manage group settings anytime.',
                style: TextStyle(
                  fontSize: 12,
                  color: _muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF0E9DC),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            height: 58,
            width: 58,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.groups_rounded,
              color: _gold,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bring everyone together',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Create a space to chat, share and stay connected.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: _muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w800,
            color: _gold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 9),
        TextField(
          controller: controller,
          maxLines: maxLines,
          textCapitalization: TextCapitalization.sentences,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.ink,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: Color(0xFFAAA59D),
              fontSize: 13,
            ),
            prefixIcon: Padding(
              padding: EdgeInsets.only(
                bottom: maxLines > 1 ? 30 : 0,
              ),
              child: Icon(
                icon,
                size: 19,
                color: _muted,
              ),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 46,
            ),
            filled: true,
            fillColor: const Color(0xFFFAF9F7),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: _border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: _border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: _gold,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _permissionTile({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 5,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
          Switch.adaptive(
            value: value,
            activeTrackColor: _gold,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(19),
      border: Border.all(color: _border),
    );
  }
}
