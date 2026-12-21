import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/models/chat_models.dart';
import 'chat_formatters.dart';

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    required this.message,
    required this.isMine,
    this.isGroup = false,
    this.busy = false,
    this.onVote,
    this.onLongPress,
    this.onOpenMedia,
    super.key,
  });

  final ChatMessage message;
  final bool isMine;
  final bool isGroup;
  final bool busy;
  final ValueChanged<int>? onVote;
  final VoidCallback? onLongPress;
  final VoidCallback? onOpenMedia;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final timeLabel = formatMessageTime(message.createdAt);
    final showFooter =
        message.isEdited || timeLabel.isNotEmpty || message.status.isNotEmpty;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Container(
          constraints: BoxConstraints(maxWidth: screenWidth * 0.78),
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 8),
          decoration: BoxDecoration(
            color: isMine ? const Color(0xFFF1E4D2) : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isMine ? 16 : 4),
              bottomRight: Radius.circular(isMine ? 4 : 16),
            ),
            border: Border.all(
              color: isMine ? const Color(0xFFE3CEB2) : const Color(0xFFEBE7E1),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isGroup && !isMine && message.senderName.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    message.senderName,
                    style: const TextStyle(
                      color: Color(0xFF8C672C),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              _content(context),
              if (showFooter) ...[
                const SizedBox(height: 5),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (message.isEdited) ...[
                      const Text(
                        'edited',
                        style: TextStyle(
                          color: Color(0xFF8A94A3),
                          fontSize: 10,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(width: 5),
                    ],
                    if (timeLabel.isNotEmpty)
                      Text(
                        timeLabel,
                        style: const TextStyle(
                          color: Color(0xFF8A94A3),
                          fontSize: 10,
                        ),
                      ),
                    if (message.status.isNotEmpty) ...[
                      const SizedBox(width: 5),
                      Text(
                        message.status,
                        style: const TextStyle(
                          color: Color(0xFF8A94A3),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    switch (message.type) {
      case 'image':
        return _tappableAttachment(_imageContent());
      case 'video':
      case 'audio':
      case 'file':
        return _tappableAttachment(_fileContent());
      case 'poll':
        return _pollContent(context);
      case 'contact':
        return _contactContent();
      case 'event':
        return _eventContent(context);
      default:
        return _textContent();
    }
  }

  Widget _tappableAttachment(Widget child) {
    if (onOpenMedia == null) return child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onOpenMedia,
      child: child,
    );
  }

  Widget _textContent() => Text(
    message.content.isEmpty ? '[${message.type}]' : message.content,
    style: const TextStyle(color: AppColors.ink, fontSize: 15, height: 1.35),
  );

  Widget _imageContent() {
    final provider = chatImageProvider(message.mediaUrl);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (provider != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image(
              image: provider,
              height: 190,
              width: 230,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _attachmentRow(
                Icons.broken_image_outlined,
                message.fileName.isEmpty ? 'Image' : message.fileName,
                message.fileSize,
              ),
            ),
          )
        else
          _attachmentRow(
            Icons.image_outlined,
            message.fileName.isEmpty ? 'Image' : message.fileName,
            message.mediaUrl.isNotEmpty ? 'Tap to preview' : 'No image URL',
          ),
        if (message.content.isNotEmpty) ...[
          const SizedBox(height: 6),
          _textContent(),
        ],
      ],
    );
  }

  Widget _fileContent() {
    final label = switch (message.type) {
      'video' => 'Video',
      'audio' => 'Audio',
      _ => 'File',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _attachmentRow(
          chatTypeIcon(message.type),
          message.fileName.isEmpty ? label : message.fileName,
          message.fileSize,
        ),
        if (message.content.isNotEmpty) ...[
          const SizedBox(height: 6),
          _textContent(),
        ],
      ],
    );
  }

  Widget _attachmentRow(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F2EC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 24, color: const Color(0xFF8C672C)),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF7B8794),
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pollContent(BuildContext context) {
    final poll = message.poll;
    if (poll == null) return _textContent();
    final total = poll.totalVotes;
    final cardWidth = MediaQuery.sizeOf(context).width * 0.62;
    return SizedBox(
      width: cardWidth,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBF4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFD9C6A8), width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFF8C672C),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    Icons.poll_outlined,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'POLL',
                        style: TextStyle(
                          color: Color(0xFF8C672C),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                      Text(
                        poll.question.isEmpty ? 'Poll' : poll.question,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 14,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (poll.multipleAnswers)
              const Padding(
                padding: EdgeInsets.only(top: 4, left: 38),
                child: Text(
                  'Select one or more',
                  style: TextStyle(
                    color: Color(0xFF6B5B45),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(height: 2),
            for (var index = 0; index < poll.options.length; index++)
              _pollOption(index, poll),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.how_to_vote_outlined,
                  size: 13,
                  color: Color(0xFF8C672C),
                ),
                const SizedBox(width: 4),
                Text(
                  '$total vote${total == 1 ? '' : 's'}',
                  style: const TextStyle(
                    color: Color(0xFF5B4A33),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (onVote != null && !busy) ...[
                  const Spacer(),
                  const Text(
                    'Tap to vote',
                    style: TextStyle(
                      color: Color(0xFF8C672C),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pollOption(int index, PollInfo poll) {
    final votes = poll.votesFor(index);
    final total = poll.totalVotes;
    final fraction = total == 0 ? 0.0 : votes / total;
    final percent = (fraction * 100).round();
    final selected = poll.hasVoted(index);
    final interactive = onVote != null && !busy;
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: interactive ? () => onVote!(index) : null,
          borderRadius: BorderRadius.circular(11),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: selected
                    ? const Color(0xFF8C672C)
                    : const Color(0xFFCDB593),
                width: selected ? 2 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned.fill(
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: fraction.clamp(0.0, 1.0),
                    child: ColoredBox(
                      color: selected
                          ? const Color(0xFFFFD9A3)
                          : const Color(0xFFFFE9CC),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      if (selected)
                        const Padding(
                          padding: EdgeInsets.only(right: 5),
                          child: Icon(
                            Icons.check_circle,
                            size: 16,
                            color: Color(0xFF8C672C),
                          ),
                        ),
                      Expanded(
                        child: Text(
                          poll.options[index],
                          style: TextStyle(
                            color: AppColors.ink,
                            fontSize: 13,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$percent%',
                        style: const TextStyle(
                          color: Color(0xFF4E3A1F),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '($votes)',
                        style: const TextStyle(
                          color: Color(0xFF6B5B45),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _contactContent() {
    final name = ChatJson.directText(message.raw, const [
      'ContactName',
      'contactName',
    ]);
    final username = ChatJson.directText(message.raw, const [
      'ContactUsername',
      'contactUsername',
    ]);
    final phone = ChatJson.directText(message.raw, const [
      'ContactPhone',
      'contactPhone',
    ]);
    final id = ChatJson.directText(message.raw, const [
      'ContactId',
      'contactId',
    ]);
    if (name.isEmpty && username.isEmpty && phone.isEmpty && id.isEmpty) {
      return _textContent();
    }
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F2EC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFFE9DCC9),
            child: Icon(
              Icons.person_outline,
              color: Color(0xFF8C672C),
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name.isEmpty ? 'Contact' : name,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (username.isNotEmpty)
                  Text(
                    '@$username',
                    style: const TextStyle(
                      color: Color(0xFF7B8794),
                      fontSize: 12,
                    ),
                  ),
                if (phone.isNotEmpty)
                  Text(
                    phone,
                    style: const TextStyle(
                      color: Color(0xFF7B8794),
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _eventContent(BuildContext context) {
    final title = ChatJson.directText(message.raw, const [
      'EventTitle',
      'eventTitle',
      'title',
      'Title',
    ]);
    final date = ChatJson.directText(message.raw, const [
      'EventDate',
      'eventDate',
      'date',
      'Date',
    ]);
    final time = ChatJson.directText(message.raw, const [
      'EventTime',
      'eventTime',
      'time',
      'Time',
    ]);
    if (title.isEmpty && date.isEmpty && time.isEmpty) {
      return _textContent();
    }
    final parsedDate = _parseEventDate(date);
    final schedule = [
      if (date.isNotEmpty) date,
      if (time.isNotEmpty) time,
    ].join(' · ');
    final cardWidth = MediaQuery.sizeOf(context).width * 0.62;
    return SizedBox(
      width: cardWidth,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBF4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFD9C6A8), width: 1.2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: const Color(0xFFD9C6A8)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    color: const Color(0xFF8C672C),
                    alignment: Alignment.center,
                    child: Text(
                      parsedDate == null
                          ? 'EVENT'
                          : _monthShort(parsedDate.month),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: parsedDate != null
                        ? Text(
                            '${parsedDate.day}',
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontSize: 20,
                              height: 1,
                              fontWeight: FontWeight.w800,
                            ),
                          )
                        : const Icon(
                            Icons.event_outlined,
                            size: 22,
                            color: Color(0xFF8C672C),
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'EVENT',
                    style: TextStyle(
                      color: Color(0xFF8C672C),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title.isEmpty ? 'Event' : title,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 14,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (schedule.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.calendar_month_outlined,
                            size: 13,
                            color: Color(0xFF8C672C),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            schedule,
                            style: const TextStyle(
                              color: Color(0xFF5B4A33),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

DateTime? _parseEventDate(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  final parsed = DateTime.tryParse(trimmed);
  if (parsed != null) return parsed;
  final match = RegExp(
    r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})$',
  ).firstMatch(trimmed);
  if (match == null) return null;
  final day = int.tryParse(match.group(1)!);
  final month = int.tryParse(match.group(2)!);
  final year = int.tryParse(match.group(3)!);
  if (day == null || month == null || year == null) return null;
  return DateTime(year, month, day);
}

String _monthShort(int month) => const [
  'JAN',
  'FEB',
  'MAR',
  'APR',
  'MAY',
  'JUN',
  'JUL',
  'AUG',
  'SEP',
  'OCT',
  'NOV',
  'DEC',
][(month - 1).clamp(0, 11)];
