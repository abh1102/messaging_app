import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/models/chat_models.dart';
import '../controllers/chat_detail_controller.dart';
import '../widgets/chat_message_bubble.dart';
import '../widgets/password_dialog.dart';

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
        builder: (dialogContext) => AlertDialog(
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

  @override
  void initState() {
    super.initState();
    _worker = ever<List<ChatMessage>>(widget.controller.messages, (_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scrollController.hasClients) return;
        final position = _scrollController.position;
        if (position.maxScrollExtent > position.pixels) {
          _scrollController.jumpTo(position.maxScrollExtent);
        }
      });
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
    return AlertDialog(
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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                tooltip: 'Attach',
                onPressed: () => _showAttachments(context),
                icon: const Icon(Icons.add_circle_outline),
                color: const Color(0xFF526176),
              ),
              Expanded(
                child: TextField(
                  controller: controller.composer,
                  minLines: 1,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => controller.sendText(),
                  style: const TextStyle(color: AppColors.ink),
                  decoration: InputDecoration(
                    hintText: 'Message',
                    hintStyle: const TextStyle(color: Color(0xFF929292)),
                    filled: true,
                    fillColor: const Color(0xFFF5F3F0),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: Color(0xFFE6E1DA)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: AppColors.gold),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Obx(
                () => IconButton.filled(
                  tooltip: 'Send message',
                  onPressed: controller.isSending.value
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
      builder: (sheetContext) => SafeArea(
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
    );
    if (type == null || !context.mounted) return;
    if (type == 'poll') {
      await _showPollComposer(context);
    } else if (type == 'contact') {
      await _showContactComposer(context);
    } else if (type == 'event') {
      await _showEventComposer(context);
    } else {
      await _showMediaComposer(context, type);
    }
  }

  Future<void> _showMediaComposer(BuildContext context, String type) async {
    final result = await _showFieldsDialog(
      context,
      title: 'Send ${_capitalize(type)}',
      fields: const [
        _FieldSpec('content', 'Caption', maxLines: 2),
        _FieldSpec('mediaUrl', 'Media URL or data URI', maxLines: 3),
        _FieldSpec('fileName', 'File name'),
        _FieldSpec('fileSize', 'File size'),
      ],
    );
    if (result == null || !context.mounted) return;
    await controller.sendMedia(
      messageType: type,
      mediaUrl: result['mediaUrl'] ?? '',
      content: result['content'] ?? '',
      fileName: result['fileName'] ?? '',
      fileSize: result['fileSize'] ?? '',
    );
  }

  Future<void> _showPollComposer(BuildContext context) async {
    final questionController = TextEditingController();
    final optionsController = TextEditingController();
    var multiple = false;
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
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
                  decoration: _dialogInputDecoration('Options (one per line)'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Allow multiple answers',
                    style: TextStyle(color: AppColors.ink, fontSize: 14),
                  ),
                  value: multiple,
                  activeThumbColor: const Color(0xFF8C672C),
                  onChanged: (value) => setDialogState(() => multiple = value),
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
    final result = await _showFieldsDialog(
      context,
      title: 'Send event',
      fields: const [
        _FieldSpec('title', 'Event title'),
        _FieldSpec('date', 'Date (YYYY-MM-DD)'),
        _FieldSpec('time', 'Time (HH:mm)'),
      ],
    );
    if (result == null || !context.mounted) return;
    await controller.sendEvent(
      title: result['title'] ?? '',
      date: result['date'] ?? '',
      time: result['time'] ?? '',
    );
  }
}

String _capitalize(String value) =>
    value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';

InputDecoration _dialogInputDecoration(String label) => InputDecoration(
  labelText: label,
  alignLabelWithHint: true,
  border: const OutlineInputBorder(),
  filled: true,
  fillColor: const Color(0xFFF9F8F6),
);

class _FieldSpec {
  const _FieldSpec(
    this.key,
    this.label, {
    this.maxLines = 1,
    this.keyboardType,
  });

  final String key;
  final String label;
  final int maxLines;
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
    builder: (dialogContext) => AlertDialog(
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
                maxLines: field.maxLines,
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
