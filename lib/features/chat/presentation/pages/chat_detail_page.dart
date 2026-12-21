import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/models/chat_attachment.dart';
import '../../domain/models/chat_models.dart';
import '../controllers/chat_detail_controller.dart';
import '../widgets/chat_attachment_picker.dart';
import '../widgets/chat_dialog_style.dart';
import '../widgets/chat_formatters.dart';
import '../widgets/chat_message_bubble.dart';
import '../widgets/password_dialog.dart';
import 'chat_attachment_preview_page.dart';

class ChatDetailPage extends GetView<ChatDetailController> {
  const ChatDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F2EA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                controller.title.value.isEmpty
                    ? 'Chat'
                    : controller.title.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (controller.isGroup.value)
                const Text(
                  'Group chat',
                  style: TextStyle(
                    color: Color(0xFF7B8794),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Chat options',
            color: Colors.white,
            onSelected: (value) => _handleMenu(context, value),
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'media',
                child: _MenuRow(
                  Icons.perm_media_outlined,
                  'Media, links and docs',
                ),
              ),
              const PopupMenuItem(
                value: 'starred',
                child: _MenuRow(Icons.star_border_rounded, 'Starred messages'),
              ),
              const PopupMenuItem(
                value: 'archive',
                child: _MenuRow(Icons.archive_outlined, 'Archive chat'),
              ),
              const PopupMenuItem(
                value: 'lock',
                child: _MenuRow(Icons.lock_outline, 'Lock chat'),
              ),
              const PopupMenuItem(
                value: 'unlock',
                child: _MenuRow(Icons.lock_open_outlined, 'Unlock chat'),
              ),
              if (controller.isGroup.value) ...[
                const PopupMenuItem(
                  value: 'group_settings',
                  child: _MenuRow(Icons.settings_outlined, 'Group settings'),
                ),
                const PopupMenuItem(
                  value: 'leave',
                  child: _MenuRow(Icons.logout_rounded, 'Leave group'),
                ),
              ],
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _MessageList(controller: controller)),
          _Composer(controller: controller),
        ],
      ),
    );
  }

  Future<void> _handleMenu(BuildContext context, String value) async {
    if (value == 'media') {
      await Get.toNamed(
        AppRoutes.chatMedia,
        arguments: {'conversationId': controller.conversationId.value},
      );
      return;
    }
    if (value == 'starred') {
      await Get.toNamed(AppRoutes.starredMessages);
      return;
    }
    if (value == 'archive') {
      await controller.setArchived(true);
      return;
    }
    if (value == 'lock') {
      final password = await showPasswordDialog(
        context,
        title: 'Lock chat',
        confirmLabel: 'Lock',
      );
      if (password != null && password.isNotEmpty) {
        await controller.lock(password);
      }
      return;
    }
    if (value == 'unlock') {
      final password = await showPasswordDialog(
        context,
        title: 'Unlock chat',
        confirmLabel: 'Unlock',
      );
      if (password != null && password.isNotEmpty) {
        await controller.unlock(password);
      }
      return;
    }
    if (value == 'group_settings') {
      await Get.toNamed(
        AppRoutes.groupSettings,
        arguments: {
          'conversationId': controller.conversationId.value,
          'title': controller.title.value,
        },
      );
      return;
    }
    if (value == 'leave') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => chatDialogThemeChild(
          dialogContext,
          AlertDialog(
            backgroundColor: Colors.white,
            title: const Text(
              'Leave group',
              style: TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w700,
              ),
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
}

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: const Color(0xFF526176)),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(color: AppColors.ink, fontSize: 14)),
      ],
    );
  }
}

class _MessageList extends StatefulWidget {
  const _MessageList({required this.controller});

  final ChatDetailController controller;

  @override
  State<_MessageList> createState() => _MessageListState();
}

class _MessageListState extends State<_MessageList> {
  final _scrollController = ScrollController();
  late final Worker _worker;
  String? _newestMessageId;

  @override
  void initState() {
    super.initState();
    if (widget.controller.messages.isNotEmpty) {
      _newestMessageId = widget.controller.messages.last.id;
      _scrollToNewest();
    }
    _worker = ever<List<ChatMessage>>(widget.controller.messages, (messages) {
      if (messages.isEmpty) {
        _newestMessageId = null;
        return;
      }
      final newestId = messages.last.id;
      // Loading older pages prepends messages but keeps the newest id, so the
      // viewport stays where the user is reading instead of jumping down.
      if (newestId == _newestMessageId) return;
      _newestMessageId = newestId;
      _scrollToNewest();
    });
  }

  void _scrollToNewest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final position = _scrollController.position;
      if (position.maxScrollExtent > position.pixels) {
        _scrollController.jumpTo(position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _worker.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return Obx(() {
      if (controller.isLoading.value && controller.messages.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.errorMessage.value.isNotEmpty &&
          controller.messages.isEmpty) {
        return _ChatError(
          message: controller.errorMessage.value,
          onRetry: () => controller.loadMessages(),
        );
      }
      if (controller.messages.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'No messages yet. Say hello!',
              style: TextStyle(color: Color(0xFF718096), fontSize: 14),
            ),
          ),
        );
      }
      final messages = controller.messages;
      final showLoadMore = controller.hasMore.value;
      return ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        itemCount: messages.length + (showLoadMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (showLoadMore && index == 0) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: controller.isLoadingMore.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : TextButton.icon(
                        onPressed: controller.loadMoreMessages,
                        icon: const Icon(Icons.history, size: 18),
                        label: const Text('Load older messages'),
                      ),
              ),
            );
          }
          final message = messages[index - (showLoadMore ? 1 : 0)];
          final mine = controller.isMine(message);
          final canEdit =
              mine && message.type == 'text' && message.id.isNotEmpty;
          return ChatMessageBubble(
            message: message,
            isMine: mine,
            isGroup: controller.isGroup.value,
            busy: controller.isActionBusy.value,
            onVote: message.id.isEmpty || message.poll == null
                ? null
                : (optionIndex) =>
                      controller.voteOnPoll(message.id, optionIndex),
            onLongPress: canEdit
                ? () => _showMessageActions(context, message)
                : null,
            onOpenMedia: () => openChatMessagePreview(
              context,
              message,
              isMine: mine,
              senderName: mine
                  ? ''
                  : (controller.isGroup.value
                        ? message.senderName
                        : controller.title.value),
            ),
          );
        },
      );
    });
  }

  Future<void> _showMessageActions(
    BuildContext context,
    ChatMessage message,
  ) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFFF7F2EA),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: AppColors.ink),
              title: const Text(
                'Edit message',
                style: TextStyle(color: AppColors.ink),
              ),
              onTap: () => Navigator.of(sheetContext).pop('edit'),
            ),
          ],
        ),
      ),
    );
    if (action != 'edit' || !context.mounted) return;
    final updated = await showDialog<String>(
      context: context,
      builder: (_) => _EditMessageDialog(initialText: message.content),
    );
    if (updated != null && updated.trim().isNotEmpty) {
      await widget.controller.editMessage(message.id, updated);
    }
  }
}

class _EditMessageDialog extends StatefulWidget {
  const _EditMessageDialog({required this.initialText});

  final String initialText;

  @override
  State<_EditMessageDialog> createState() => _EditMessageDialogState();
}

class _EditMessageDialogState extends State<_EditMessageDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return chatDialogThemeChild(
      context,
      AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          'Edit message',
          style: TextStyle(
            color: AppColors.ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: TextField(
          controller: _controller,
          autofocus: true,
          maxLines: 4,
          minLines: 1,
          style: const TextStyle(color: AppColors.ink),
          decoration: _dialogInputDecoration('Message'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _ChatError extends StatelessWidget {
  const _ChatError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 42,
              color: Color(0xFF8794A5),
            ),
            const SizedBox(height: 12),
            const Text(
              'Could not load messages',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF718096), fontSize: 13),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({required this.controller});

  final ChatDetailController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEAE5DD))),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(() {
              if (!controller.isPickingAttachment.value) {
                return const SizedBox.shrink();
              }
              return const Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF8C672C),
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Preparing attachment…',
                      style: TextStyle(
                        color: Color(0xFF526176),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }),
            Obx(() {
              final attachment = controller.pendingAttachment.value;
              if (attachment == null) return const SizedBox.shrink();
              return _PendingAttachmentCard(
                attachment: attachment,
                onRemove: controller.clearPendingAttachment,
              );
            }),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Obx(
                    () => IconButton(
                      tooltip: 'Attach',
                      onPressed:
                          controller.isPickingAttachment.value ||
                              controller.isSending.value
                          ? null
                          : () => _showAttachments(context),
                      icon: const Icon(Icons.add_circle_outline),
                      color: const Color(0xFF526176),
                      disabledColor: AppColors.muted,
                    ),
                  ),
                  Expanded(
                    child: Obx(
                      () => TextField(
                        controller: controller.composer,
                        minLines: 1,
                        maxLines: 5,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => controller.sendText(),
                        style: const TextStyle(color: AppColors.ink),
                        decoration: InputDecoration(
                          hintText: controller.pendingAttachment.value == null
                              ? 'Message'
                              : 'Add a caption…',
                          hintStyle: const TextStyle(color: Color(0xFF929292)),
                          filled: true,
                          fillColor: const Color(0xFFF5F3F0),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 11,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: const BorderSide(
                              color: Color(0xFFE6E1DA),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: const BorderSide(color: AppColors.gold),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Obx(
                    () => IconButton.filled(
                      tooltip: controller.pendingAttachment.value == null
                          ? 'Send message'
                          : 'Send attachment',
                      onPressed:
                          controller.isSending.value ||
                              controller.isPickingAttachment.value
                          ? null
                          : controller.sendText,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppColors.muted,
                        minimumSize: const Size(44, 44),
                      ),
                      icon: controller.isSending.value
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAttachments(BuildContext context) async {
    final type = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFFF7F2EA),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) => chatDialogThemeChild(
        sheetContext,
        SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 6),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Send',
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    _AttachmentOption(
                      icon: Icons.image_outlined,
                      label: 'Image',
                      value: 'image',
                      onTap: (value) => Navigator.of(sheetContext).pop(value),
                    ),
                    _AttachmentOption(
                      icon: Icons.videocam_outlined,
                      label: 'Video',
                      value: 'video',
                      onTap: (value) => Navigator.of(sheetContext).pop(value),
                    ),
                    _AttachmentOption(
                      icon: Icons.audiotrack_outlined,
                      label: 'Audio',
                      value: 'audio',
                      onTap: (value) => Navigator.of(sheetContext).pop(value),
                    ),
                    _AttachmentOption(
                      icon: Icons.insert_drive_file_outlined,
                      label: 'File',
                      value: 'file',
                      onTap: (value) => Navigator.of(sheetContext).pop(value),
                    ),
                    _AttachmentOption(
                      icon: Icons.poll_outlined,
                      label: 'Poll',
                      value: 'poll',
                      onTap: (value) => Navigator.of(sheetContext).pop(value),
                    ),
                    _AttachmentOption(
                      icon: Icons.contact_page_outlined,
                      label: 'Contact',
                      value: 'contact',
                      onTap: (value) => Navigator.of(sheetContext).pop(value),
                    ),
                    _AttachmentOption(
                      icon: Icons.event_outlined,
                      label: 'Event',
                      value: 'event',
                      onTap: (value) => Navigator.of(sheetContext).pop(value),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
    if (type == null || !context.mounted) return;
    if (type == 'poll') {
      await _showPollComposer(context);
    } else if (type == 'contact') {
      await _showContactComposer(context);
    } else if (type == 'event') {
      await _showEventComposer(context);
    } else {
      await _pickDeviceAttachment(context, type);
    }
  }

  Future<void> _pickDeviceAttachment(BuildContext context, String type) async {
    if (controller.isPickingAttachment.value) return;
    controller.isPickingAttachment.value = true;
    try {
      final picked = await pickChatAttachment(type);
      if (picked != null) controller.setPendingAttachment(picked);
    } on ChatAttachmentPickException catch (error) {
      if (context.mounted) {
        Get.snackbar(
          'Saanbit',
          error.message,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
      }
    } finally {
      controller.isPickingAttachment.value = false;
    }
  }

  Future<void> _showPollComposer(BuildContext context) async {
    final questionController = TextEditingController();
    final optionsController = TextEditingController();
    var multiple = false;
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => chatDialogThemeChild(
        dialogContext,
        StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            backgroundColor: Colors.white,
            title: const Text(
              'Create poll',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: questionController,
                    style: const TextStyle(color: AppColors.ink),
                    decoration: _dialogInputDecoration('Question'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: optionsController,
                    maxLines: 4,
                    style: const TextStyle(color: AppColors.ink),
                    decoration: _dialogInputDecoration(
                      'Options (one per line)',
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Allow multiple answers',
                      style: TextStyle(color: AppColors.ink, fontSize: 14),
                    ),
                    value: multiple,
                    activeThumbColor: const Color(0xFF8C672C),
                    onChanged: (value) =>
                        setDialogState(() => multiple = value),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Send'),
              ),
            ],
          ),
        ),
      ),
    );
    if (submitted != true || !context.mounted) return;
    final options = optionsController.text
        .split(RegExp(r'[\n,]'))
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList();
    await controller.sendPoll(
      question: questionController.text,
      options: options,
      multipleAnswers: multiple,
    );
  }

  Future<void> _showContactComposer(BuildContext context) async {
    final result = await _showFieldsDialog(
      context,
      title: 'Send contact',
      fields: const [
        _FieldSpec('name', 'Name'),
        _FieldSpec('username', 'Username'),
        _FieldSpec('phone', 'Phone', keyboardType: TextInputType.phone),
        _FieldSpec('contactId', 'Contact user ID'),
      ],
    );
    if (result == null || !context.mounted) return;
    await controller.sendContact(
      name: result['name'] ?? '',
      username: result['username'] ?? '',
      phone: result['phone'] ?? '',
      contactId: result['contactId'] ?? '',
    );
  }

  Future<void> _showEventComposer(BuildContext context) async {
    final draft = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const _EventComposerDialog(),
    );
    if (draft == null || !context.mounted) return;
    await controller.sendEvent(
      title: draft['title'] ?? '',
      date: draft['date'] ?? '',
      time: draft['time'] ?? '',
    );
  }
}

class _PendingAttachmentCard extends StatelessWidget {
  const _PendingAttachmentCard({
    required this.attachment,
    required this.onRemove,
  });

  final ChatAttachmentDraft attachment;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final imageProvider = attachment.type == 'image'
        ? chatImageProvider(attachment.mediaUrl)
        : null;
    final typeLabel = attachment.type.isEmpty
        ? 'File'
        : '${attachment.type[0].toUpperCase()}${attachment.type.substring(1)}';
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F5EE),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD9C6A8)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 52,
              height: 52,
              child: imageProvider != null
                  ? Image(
                      image: imageProvider,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _typeIcon(),
                    )
                  : ColoredBox(
                      color: const Color(0xFFF0E7DA),
                      child: _typeIcon(),
                    ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  attachment.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$typeLabel · ${attachment.fileSize}',
                  style: const TextStyle(
                    color: Color(0xFF526176),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove attachment',
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, size: 20),
            color: const Color(0xFF526176),
          ),
        ],
      ),
    );
  }

  Widget _typeIcon() {
    return Center(
      child: Icon(
        chatTypeIcon(attachment.type),
        size: 24,
        color: const Color(0xFF8C672C),
      ),
    );
  }
}

class _EventComposerDialog extends StatefulWidget {
  const _EventComposerDialog();

  @override
  State<_EventComposerDialog> createState() => _EventComposerDialogState();
}

class _EventComposerDialogState extends State<_EventComposerDialog> {
  final _titleController = TextEditingController();
  DateTime? _date;
  TimeOfDay? _time;
  String _error = '';

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
      builder: (context, child) => chatDialogThemeChild(context, child!),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
      builder: (context, child) => chatDialogThemeChild(context, child!),
    );
    if (picked != null && mounted) setState(() => _time = picked);
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Event title is required.');
      return;
    }
    final date = _date == null
        ? ''
        : '${_date!.year.toString().padLeft(4, '0')}-'
              '${_date!.month.toString().padLeft(2, '0')}-'
              '${_date!.day.toString().padLeft(2, '0')}';
    final time = _time == null
        ? ''
        : '${_time!.hour.toString().padLeft(2, '0')}:'
              '${_time!.minute.toString().padLeft(2, '0')}';
    Navigator.of(
      context,
    ).pop(<String, String>{'title': title, 'date': date, 'time': time});
  }

  @override
  Widget build(BuildContext context) {
    return chatDialogThemeChild(
      context,
      AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          'Send event',
          style: TextStyle(
            color: AppColors.ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _titleController,
                style: const TextStyle(color: AppColors.ink),
                decoration: _dialogInputDecoration('Event title'),
              ),
              if (_error.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Text(
                    _error,
                    style: const TextStyle(
                      color: Color(0xFFB3261E),
                      fontSize: 12,
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month_outlined, size: 19),
                label: Text(
                  _date == null
                      ? 'Choose date'
                      : '${_date!.day.toString().padLeft(2, '0')}/'
                            '${_date!.month.toString().padLeft(2, '0')}/'
                            '${_date!.year}',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.ink,
                  backgroundColor: const Color(0xFFF9F6F1),
                  side: const BorderSide(color: Color(0xFFD8C3A6)),
                  minimumSize: const Size.fromHeight(46),
                  alignment: Alignment.centerLeft,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickTime,
                icon: const Icon(Icons.schedule_outlined, size: 19),
                label: Text(
                  _time == null
                      ? 'Choose time'
                      : '${_time!.hour.toString().padLeft(2, '0')}:'
                            '${_time!.minute.toString().padLeft(2, '0')}',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.ink,
                  backgroundColor: const Color(0xFFF9F6F1),
                  side: const BorderSide(color: Color(0xFFD8C3A6)),
                  minimumSize: const Size.fromHeight(46),
                  alignment: Alignment.centerLeft,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(onPressed: _submit, child: const Text('Send')),
        ],
      ),
    );
  }
}

InputDecoration _dialogInputDecoration(String label) => InputDecoration(
  labelText: label,
  alignLabelWithHint: true,
  labelStyle: const TextStyle(color: Color(0xFF526176), fontSize: 14),
  floatingLabelStyle: const TextStyle(
    color: Color(0xFF8C672C),
    fontSize: 13,
    fontWeight: FontWeight.w700,
  ),
  hintStyle: const TextStyle(color: Color(0xFF8A94A3)),
  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: Color(0xFFCFC8BC)),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: Color(0xFFCFC8BC)),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: Color(0xFF8C672C), width: 1.6),
  ),
  filled: true,
  fillColor: const Color(0xFFF9F8F6),
);

class _FieldSpec {
  const _FieldSpec(this.key, this.label, {this.keyboardType});

  final String key;
  final String label;
  final TextInputType? keyboardType;
}

Future<Map<String, String>?> _showFieldsDialog(
  BuildContext context, {
  required String title,
  required List<_FieldSpec> fields,
}) {
  final controllers = {
    for (final field in fields) field.key: TextEditingController(),
  };
  return showDialog<Map<String, String>>(
    context: context,
    builder: (dialogContext) => chatDialogThemeChild(
      dialogContext,
      AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final field in fields) ...[
                TextField(
                  controller: controllers[field.key],
                  keyboardType: field.keyboardType,
                  style: const TextStyle(color: AppColors.ink),
                  decoration: _dialogInputDecoration(field.label),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop({
              for (final entry in controllers.entries)
                entry.key: entry.value.text,
            }),
            child: const Text('Send'),
          ),
        ],
      ),
    ),
  );
}

class _AttachmentOption extends StatelessWidget {
  const _AttachmentOption({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 92,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => onTap(value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0E7DA),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: const Color(0xFF8C672C), size: 22),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
