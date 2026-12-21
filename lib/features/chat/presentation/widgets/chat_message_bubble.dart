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
    super.key,
  });

  final ChatMessage message;
  final bool isMine;
  final bool isGroup;
  final bool busy;
  final ValueChanged<int>? onVote;
  final VoidCallback? onLongPress;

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
        return _imageContent();
      case 'video':
      case 'audio':
      case 'file':
        return _fileContent();
      case 'poll':
        return _pollContent();
      case 'contact':
        return _contactContent();
      case 'event':
        return _eventContent();
      default:
        return _textContent();
    }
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
            message.mediaUrl.isNotEmpty
                ? 'Tap and hold to view'
                : 'No image URL',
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

  Widget _pollContent() {
    final poll = message.poll;
    if (poll == null) return _textContent();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.poll_outlined, size: 18, color: Color(0xFF8C672C)),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                poll.question.isEmpty ? 'Poll' : poll.question,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        if (poll.multipleAnswers)
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Text(
              'Select one or more',
              style: TextStyle(color: Color(0xFF7B8794), fontSize: 11),
            ),
          ),
        for (var index = 0; index < poll.options.length; index++)
          _pollOption(index, poll),
        const SizedBox(height: 5),
        Text(
          '${poll.totalVotes} vote${poll.totalVotes == 1 ? '' : 's'}',
          style: const TextStyle(color: Color(0xFF7B8794), fontSize: 11),
        ),
      ],
    );
  }

  Widget _pollOption(int index, PollInfo poll) {
    final votes = poll.votesFor(index);
    final total = poll.totalVotes;
    final fraction = total == 0 ? 0.0 : votes / total;
    final selected = poll.hasVoted(index);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onVote == null || busy ? null : () => onVote!(index),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected
                    ? const Color(0xFFB9925E)
                    : const Color(0xFFE2DDD5),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned.fill(
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: fraction.clamp(0.0, 1.0),
                    child: const ColoredBox(color: Color(0x33E9C89F)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          poll.options[index],
                          style: const TextStyle(
                            color: AppColors.ink,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      if (selected)
                        const Padding(
                          padding: EdgeInsets.only(right: 5),
                          child: Icon(
                            Icons.check_circle,
                            size: 15,
                            color: Color(0xFF8C672C),
                          ),
                        ),
                      Text(
                        '$votes',
                        style: const TextStyle(
                          color: Color(0xFF526176),
                          fontSize: 12,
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

  Widget _eventContent() {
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
    final schedule = [
      if (date.isNotEmpty) date,
      if (time.isNotEmpty) time,
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F2EC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.event_outlined, size: 24, color: Color(0xFF8C672C)),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title.isEmpty ? 'Event' : title,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (schedule.isNotEmpty)
                  Text(
                    schedule,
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
}
