import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/models/chat_models.dart';
import '../controllers/chat_media_controller.dart';
import '../widgets/chat_formatters.dart';
import 'chat_attachment_preview_page.dart';

class ChatMediaPage extends GetView<ChatMediaController> {
  const ChatMediaPage({super.key});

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
          'Media, links and docs',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: Obx(() {
        return Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final type in ChatMediaController.types)
                        ChoiceChip(
                          label: Text(_capitalize(type)),
                          selected: controller.type.value == type,
                          showCheckmark: false,
                          onSelected: (_) => controller.setType(type),
                          labelStyle: TextStyle(
                            color: controller.type.value == type
                                ? const Color(0xFF8C672C)
                                : const Color(0xFF526176),
                            fontSize: 13,
                            fontWeight: controller.type.value == type
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                          backgroundColor: const Color(0xFFF7F4F0),
                          selectedColor: const Color(0xFFF4F0E9),
                          side: BorderSide(
                            color: controller.type.value == type
                                ? const Color(0xFFD8C3A6)
                                : Colors.transparent,
                          ),
                          shape: const StadiumBorder(),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _FilterDropdown(
                          label: 'Sent by',
                          value: controller.sentBy.value,
                          options: ChatMediaController.senders,
                          onChanged: controller.setSender,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _FilterDropdown(
                          label: 'Sort by',
                          value: controller.sortBy.value,
                          options: ChatMediaController.sortOptions,
                          onChanged: controller.setSort,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE9E9E9)),
            Expanded(child: _buildBody()),
          ],
        );
      }),
    );
  }

  Widget _buildBody() {
    if (controller.isLoading.value && controller.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.errorMessage.value.isNotEmpty && controller.items.isEmpty) {
      return _MediaHint(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load media',
        subtitle: controller.errorMessage.value,
        actionLabel: 'Retry',
        onAction: controller.load,
      );
    }
    if (controller.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => controller.load(silent: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 100),
            _MediaHint(
              icon: Icons.perm_media_outlined,
              title: 'Nothing here yet',
              subtitle: 'Shared media, files and links will appear here.',
            ),
          ],
        ),
      );
    }
    final items = controller.items;
    return RefreshIndicator(
      onRefresh: () => controller.load(silent: true),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(14),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) =>
            _MediaCard(item: items[index], fallbackType: controller.type.value),
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF8A94A3), fontSize: 11),
        ),
        DropdownButton<String>(
          value: value,
          isExpanded: true,
          isDense: true,
          dropdownColor: Colors.white,
          underline: const SizedBox.shrink(),
          icon: const Icon(
            Icons.expand_more,
            size: 19,
            color: Color(0xFF526176),
          ),
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          items: [
            for (final option in options)
              DropdownMenuItem(value: option, child: Text(_capitalize(option))),
          ],
          onChanged: (next) {
            if (next != null) onChanged(next);
          },
        ),
      ],
    );
  }
}

class _MediaCard extends StatelessWidget {
  const _MediaCard({required this.item, required this.fallbackType});

  final Map<String, dynamic> item;
  final String fallbackType;

  @override
  Widget build(BuildContext context) {
    final type = ChatJson.directText(item, const [
      'MessageType',
      'messageType',
      'type',
      'Type',
    ], fallback: fallbackType);
    final title = ChatJson.directText(item, const [
      'FileName',
      'fileName',
      'filename',
      'title',
      'Title',
      'name',
      'Name',
      'Content',
      'content',
    ]);
    final url = _mediaUrl(item);
    final createdAt = ChatJson.directDate(item, const [
      'createdAt',
      'CreatedAt',
      'timestamp',
      'Date',
    ]);
    final sender = ChatJson.directText(item, const [
      'senderName',
      'SenderName',
      'senderUsername',
    ]);
    final fileName = ChatJson.directText(item, const [
      'FileName',
      'fileName',
      'filename',
      'name',
      'Name',
    ]);
    final displayName = fileName.isNotEmpty
        ? fileName
        : (title.isNotEmpty ? title : _capitalize(type));
    final fileSize = ChatJson.directText(item, const [
      'FileSize',
      'fileSize',
      'size',
      'Size',
    ]);
    final caption = ChatJson.directText(item, const [
      'Content',
      'content',
      'caption',
      'Caption',
    ]);
    final messageId = ChatJson.directText(item, const [
      '_id',
      'id',
      'messageId',
      'MessageId',
    ]);
    final previewType = _previewType(type, url, displayName);
    final isMine = ChatJson.directBool(item, const [
      'isMine',
      'isSender',
      'mine',
    ]);
    final subtitle = [
      _capitalize(previewType),
      if (createdAt != null) formatChatTime(createdAt),
      if (sender.isNotEmpty) sender,
    ].join(' · ');
    final provider = chatImageProvider(url);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDE7DD)),
      ),
      child: ListTile(
        onTap: () => openChatAttachmentPreview(
          context,
          type: previewType,
          mediaUrl: url,
          fileName: displayName,
          fileSize: fileSize,
          caption: caption,
          senderName: sender,
          createdAt: createdAt,
          isMine: isMine,
          messageId: messageId,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFF0E7DA),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            chatTypeIcon(previewType),
            color: const Color(0xFF8C672C),
            size: 21,
          ),
        ),
        title: Text(
          displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Color(0xFF7B8794), fontSize: 12),
        ),
        trailing: provider != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image(
                  image: provider,
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.chevron_right, color: Color(0xFF8A96A5)),
                ),
              )
            : const Icon(Icons.chevron_right, color: Color(0xFF8A96A5)),
      ),
    );
  }

  String _mediaUrl(Map<String, dynamic> item) {
    final direct = ChatJson.directText(item, const [
      'MediaUrl',
      'mediaUrl',
      'fileUrl',
      'FileUrl',
      'url',
      'Url',
      'link',
      'Link',
    ]);
    if (direct.isNotEmpty) return direct;
    final media = item['media'] ?? item['Media'];
    if (media is String) return media;
    if (media is Map) {
      return ChatJson.text(media, const ['url', 'Url', 'MediaUrl', 'mediaUrl']);
    }
    return '';
  }

  static String _previewType(String type, String url, String fileName) {
    final normalized = type.trim().toLowerCase();
    const known = {'image', 'video', 'audio', 'file'};
    if (known.contains(normalized)) return normalized;
    if (chatImageProvider(url) != null) return 'image';
    final lowerUrl = url.toLowerCase();
    if (lowerUrl.startsWith('data:video/') ||
        RegExp(
          r'\.(mp4|mov|webm|mkv|3gp)(\?|$)',
          caseSensitive: false,
        ).hasMatch(fileName)) {
      return 'video';
    }
    if (lowerUrl.startsWith('data:audio/') ||
        RegExp(
          r'\.(mp3|wav|m4a|aac|ogg)(\?|$)',
          caseSensitive: false,
        ).hasMatch(fileName)) {
      return 'audio';
    }
    return 'file';
  }
}

class _MediaHint extends StatelessWidget {
  const _MediaHint({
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

String _capitalize(String value) =>
    value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';
