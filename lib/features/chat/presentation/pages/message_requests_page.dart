import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/models/chat_models.dart';
import '../controllers/message_requests_controller.dart';
import '../widgets/chat_avatar.dart';
import '../widgets/chat_formatters.dart';

class MessageRequestsPage extends GetView<MessageRequestsController> {
  const MessageRequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F2EA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.ink,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          title: const Text(
            'Message requests',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          bottom: const TabBar(
            labelColor: AppColors.ink,
            unselectedLabelColor: Color(0xFF7B8794),
            indicatorColor: AppColors.gold,
            tabs: [
              Tab(text: 'Requests'),
              Tab(text: 'Declined'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _RequestsList(controller: controller, declined: false),
            _RequestsList(controller: controller, declined: true),
          ],
        ),
      ),
    );
  }
}

class _RequestsList extends StatelessWidget {
  const _RequestsList({required this.controller, required this.declined});

  final MessageRequestsController controller;
  final bool declined;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = declined ? controller.declined : controller.received;
      final isLoading = declined
          ? controller.isLoadingDeclined.value
          : controller.isLoadingReceived.value;
      final error = declined
          ? controller.declinedError.value
          : controller.receivedError.value;

      if (isLoading && items.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (error.isNotEmpty && items.isEmpty) {
        return _RequestsHint(
          icon: Icons.cloud_off_outlined,
          title: 'Could not load requests',
          subtitle: error,
          actionLabel: 'Retry',
          onAction: declined
              ? controller.loadDeclined
              : controller.loadReceived,
        );
      }
      if (items.isEmpty) {
        return RefreshIndicator(
          onRefresh: () => declined
              ? controller.loadDeclined(silent: true)
              : controller.loadReceived(silent: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              const SizedBox(height: 100),
              _RequestsHint(
                icon: declined
                    ? Icons.do_not_disturb_alt_outlined
                    : Icons.mark_chat_unread_outlined,
                title: declined
                    ? 'No declined requests'
                    : 'No pending requests',
                subtitle: declined
                    ? 'Requests you decline will be listed here.'
                    : "Messages from people you haven't chatted with will appear here.",
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () => declined
            ? controller.loadDeclined(silent: true)
            : controller.loadReceived(silent: true),
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(14),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) => _RequestCard(
            request: items[index],
            declined: declined,
            busy: controller.busyId.value == items[index].id,
            onAccept: controller.busyId.value.isEmpty
                ? () => controller.accept(items[index])
                : null,
            onDecline: controller.busyId.value.isEmpty
                ? () => controller.decline(items[index])
                : null,
          ),
        ),
      );
    });
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.declined,
    required this.busy,
    required this.onAccept,
    required this.onDecline,
  });

  final MessageRequest request;
  final bool declined;
  final bool busy;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  @override
  Widget build(BuildContext context) {
    final displayName = request.senderName.isEmpty
        ? 'Unknown user'
        : request.senderName;
    final timeLabel = formatChatTime(request.createdAt);
    final details = [
      if (request.username.isNotEmpty) '@${request.username}',
      if (request.preview.isNotEmpty)
        declined
            ? request.preview
            : request.preview.length > 60
            ? '${request.preview.substring(0, 60)}…'
            : request.preview,
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDE7DD)),
      ),
      child: Row(
        children: [
          ChatAvatar(label: displayName, isGroup: false, size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (timeLabel.isNotEmpty)
                      Text(
                        timeLabel,
                        style: const TextStyle(
                          color: Color(0xFF8A94A3),
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    details.join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF7B8794),
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          if (declined)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Text(
                'Declined',
                style: TextStyle(
                  color: Color(0xFF9AA3AF),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else if (busy)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else ...[
            IconButton(
              tooltip: 'Accept request',
              onPressed: onAccept,
              icon: const Icon(
                Icons.check_circle_outline,
                color: Color(0xFF2E8B57),
              ),
            ),
            IconButton(
              tooltip: 'Decline request',
              onPressed: onDecline,
              icon: const Icon(Icons.cancel_outlined, color: Color(0xFFB3261E)),
            ),
          ],
        ],
      ),
    );
  }
}

class _RequestsHint extends StatelessWidget {
  const _RequestsHint({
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
