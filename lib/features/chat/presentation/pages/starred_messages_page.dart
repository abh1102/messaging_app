import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../controllers/starred_messages_controller.dart';
import '../widgets/chat_message_bubble.dart';
import 'chat_attachment_preview_page.dart';

class StarredMessagesPage extends GetView<StarredMessagesController> {
  const StarredMessagesPage({super.key});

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
          'Starred messages',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.messages.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.errorMessage.value.isNotEmpty &&
            controller.messages.isEmpty) {
          return _StarredHint(
            icon: Icons.cloud_off_outlined,
            title: 'Could not load starred messages',
            subtitle: controller.errorMessage.value,
            actionLabel: 'Retry',
            onAction: controller.load,
          );
        }
        if (controller.messages.isEmpty) {
          return RefreshIndicator(
            onRefresh: () => controller.load(silent: true),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 100),
                _StarredHint(
                  icon: Icons.star_border_rounded,
                  title: 'No starred messages',
                  subtitle: 'Messages you star will be saved here.',
                ),
              ],
            ),
          );
        }
        final messages = controller.messages;
        return RefreshIndicator(
          onRefresh: () => controller.load(silent: true),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(14),
            itemCount: messages.length,
            itemBuilder: (context, index) => ChatMessageBubble(
              message: messages[index],
              isMine: false,
              isGroup: messages[index].senderName.isNotEmpty,
              onOpenMedia: () => openChatMessagePreview(
                context,
                messages[index],
                senderName: messages[index].senderName,
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _StarredHint extends StatelessWidget {
  const _StarredHint({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: const Color(0xFF8794A5)),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF718096), fontSize: 13),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 14),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
