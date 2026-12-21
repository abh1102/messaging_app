import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../chat/domain/models/chat_models.dart';
import '../../../chat/presentation/controllers/chats_controller.dart';
import '../../../chat/presentation/widgets/chat_avatar.dart';
import '../../../chat/presentation/widgets/chat_formatters.dart';
import '../../../chat/presentation/widgets/new_chat_sheet.dart';
import '../../../chat/presentation/widgets/password_dialog.dart';
import '../controllers/home_controller.dart';
import 'home_navigation_drawer.dart';

class ChatsPage extends GetView<HomeController> {
  const ChatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final chats = Get.find<ChatsController>();
    final actionStyle = IconButton.styleFrom(
      backgroundColor: const Color(0xFFF3F4F5),
      foregroundColor: AppColors.ink,
      fixedSize: const Size(40, 40),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 12, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Chats',
                      style: TextStyle(
                        fontSize: 29,
                        height: 1.1,
                        letterSpacing: -0.8,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Message requests',
                    onPressed: () => Get.toNamed(AppRoutes.messageRequests),
                    icon: const Icon(Icons.mark_chat_unread_outlined),
                    style: actionStyle,
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: 'New group',
                    onPressed: () => Get.toNamed(AppRoutes.createGroup),
                    icon: const Icon(Icons.group_add_outlined),
                    style: actionStyle,
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: 'Open navigation menu',
                    onPressed: () => _openDrawer(context),
                    icon: const Icon(Icons.more_horiz),
                    style: actionStyle,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                onChanged: controller.updateSearchQuery,
                style: const TextStyle(color: AppColors.ink),
                decoration: InputDecoration(
                  hintText: 'Search or start a new chat',
                  hintStyle: const TextStyle(color: Color(0xFF929292)),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF8191A6),
                    size: 21,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: const BorderSide(color: Color(0xFFE4E4E4)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: const BorderSide(color: AppColors.gold),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 42,
          child: Obx(() {
            final selectedFilter = controller.selectedChatFilter.value;
            return ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              scrollDirection: Axis.horizontal,
              itemCount: HomeController.chatFilters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = HomeController.chatFilters[index];
                final selected = selectedFilter == filter;
                return ChoiceChip(
                  label: Text(filter),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) => controller.selectChatFilter(filter),
                  labelStyle: TextStyle(
                    color: selected
                        ? const Color(0xFF8C672C)
                        : const Color(0xFF526176),
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  backgroundColor: Colors.white,
                  selectedColor: const Color(0xFFF4F0E9),
                  side: BorderSide(
                    color: selected
                        ? const Color(0xFFD8C3A6)
                        : Colors.transparent,
                  ),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                );
              },
            );
          }),
        ),
        const Divider(height: 1, color: Color(0xFFE9E9E9)),
        Expanded(
          child: Obx(() {
            final query = controller.searchQuery.value;
            final filter = controller.selectedChatFilter.value;
            if (chats.isLoading.value && chats.conversations.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (chats.errorMessage.value.isNotEmpty &&
                chats.conversations.isEmpty) {
              return _EmptyState(
                icon: Icons.cloud_off_outlined,
                title: 'Could not load chats',
                subtitle: chats.errorMessage.value,
                actionLabel: 'Retry',
                onAction: chats.loadConversations,
              );
            }
            final visible = chats.filteredConversations(
              query: query,
              filter: filter,
            );
            if (visible.isEmpty) {
              final filtered = query.trim().isNotEmpty || filter != 'All';
              return RefreshIndicator(
                onRefresh: () => chats.loadConversations(silent: true),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 80),
                    _EmptyState(
                      icon: filtered
                          ? Icons.search_off_rounded
                          : Icons.chat_bubble_outline_rounded,
                      title: filtered
                          ? 'No chats match your filters'
                          : 'No conversations yet',
                      subtitle: filtered
                          ? 'Try another search or filter.'
                          : 'Start a private chat or create a group.',
                      actionLabel: filtered ? null : 'New chat',
                      onAction: filtered
                          ? null
                          : () => showNewChatSheet(context),
                    ),
                  ],
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () => chats.loadConversations(silent: true),
              child: ListView.separated(
                key: const ValueKey('conversationsList'),
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(top: 4, bottom: 96),
                itemCount: visible.length,
                separatorBuilder: (_, _) => const Divider(
                  height: 1,
                  indent: 78,
                  color: Color(0xFFECECEC),
                ),
                itemBuilder: (context, index) => _ConversationTile(
                  conversation: visible[index],
                  chats: chats,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  void _openDrawer(BuildContext context) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close navigation menu',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) {
        return HomeNavigationDrawer(
          onClose: Get.back,
          onSelect: (item) {
            Get.back();
            controller.selectDrawerItem(item);
          },
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final slide =
            Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            );
        return SlideTransition(position: slide, child: child);
      },
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.conversation, required this.chats});

  final ChatConversation conversation;
  final ChatsController chats;

  @override
  Widget build(BuildContext context) {
    final hasUnread = conversation.unreadCount > 0;
    final subtitle = conversation.subtitle.isEmpty
        ? 'No messages yet'
        : conversation.subtitle;
    final timeLabel = formatChatTime(conversation.lastActivityAt);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () async {
          await Get.toNamed(
            AppRoutes.chatDetail,
            arguments: {
              'conversationId': conversation.id,
              'title': conversation.title,
              'isGroup': conversation.isGroup,
            },
          );
          if (Get.isRegistered<ChatsController>()) {
            unawaited(
              Get.find<ChatsController>().loadConversations(silent: true),
            );
          }
        },
        onLongPress: () => _showActions(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Row(
            children: [
              ChatAvatar(
                label: conversation.title,
                isGroup: conversation.isGroup,
                imageSource: conversation.avatar,
                size: 50,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            conversation.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (conversation.isLocked) ...[
                          const Icon(
                            Icons.lock_outline,
                            size: 14,
                            color: Color(0xFF8A94A3),
                          ),
                          const SizedBox(width: 4),
                        ],
                        if (timeLabel.isNotEmpty)
                          Text(
                            timeLabel,
                            style: TextStyle(
                              color: hasUnread
                                  ? const Color(0xFF8C672C)
                                  : const Color(0xFF8A94A3),
                              fontSize: 11,
                              fontWeight: hasUnread
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (conversation.isGroup) ...[
                          const Icon(
                            Icons.groups_2_outlined,
                            size: 14,
                            color: Color(0xFF8A94A3),
                          ),
                          const SizedBox(width: 4),
                        ],
                        Expanded(
                          child: Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: hasUnread
                                  ? AppColors.ink
                                  : const Color(0xFF7B8794),
                              fontSize: 13,
                              fontWeight: hasUnread
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                        if (conversation.isArchived) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.archive_outlined,
                            size: 15,
                            color: Color(0xFF8A94A3),
                          ),
                        ],
                        if (hasUnread) ...[
                          const SizedBox(width: 8),
                          Container(
                            constraints: const BoxConstraints(minWidth: 20),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.gold,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              conversation.unreadCount > 99
                                  ? '99+'
                                  : '${conversation.unreadCount}',
                              style: const TextStyle(
                                color: AppColors.ink,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showActions(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFF7F2EA),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text(
                conversation.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (conversation.unreadCount > 0)
              ListTile(
                leading: const Icon(
                  Icons.mark_chat_read_outlined,
                  color: AppColors.ink,
                ),
                title: const Text(
                  'Mark as read',
                  style: TextStyle(color: AppColors.ink),
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  chats.markRead(conversation);
                },
              ),
            ListTile(
              leading: Icon(
                conversation.isArchived
                    ? Icons.unarchive_outlined
                    : Icons.archive_outlined,
                color: AppColors.ink,
              ),
              title: Text(
                conversation.isArchived ? 'Unarchive chat' : 'Archive chat',
                style: const TextStyle(color: AppColors.ink),
              ),
              onTap: () {
                Navigator.of(sheetContext).pop();
                chats.setArchived(conversation, !conversation.isArchived);
              },
            ),
            ListTile(
              leading: Icon(
                conversation.isLocked
                    ? Icons.lock_open_outlined
                    : Icons.lock_outline,
                color: AppColors.ink,
              ),
              title: Text(
                conversation.isLocked ? 'Unlock chat' : 'Lock chat',
                style: const TextStyle(color: AppColors.ink),
              ),
              onTap: () async {
                final locking = !conversation.isLocked;
                Navigator.of(sheetContext).pop();
                final password = await showPasswordDialog(
                  context,
                  title: locking ? 'Lock chat' : 'Unlock chat',
                  confirmLabel: locking ? 'Lock' : 'Unlock',
                );
                if (password == null || password.isEmpty) return;
                if (locking) {
                  await chats.lock(conversation, password);
                } else {
                  await chats.unlock(conversation, password);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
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
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add_comment_outlined, size: 18),
                label: Text(actionLabel!),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.ink,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
