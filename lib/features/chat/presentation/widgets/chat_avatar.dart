import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'chat_formatters.dart';

class ChatAvatar extends StatelessWidget {
  const ChatAvatar({
    required this.label,
    required this.isGroup,
    this.imageSource = '',
    this.size = 50,
    super.key,
  });

  final String label;
  final bool isGroup;
  final String imageSource;
  final double size;

  @override
  Widget build(BuildContext context) {
    final provider = chatImageProvider(imageSource);
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isGroup ? const Color(0xFFE9DCC9) : const Color(0xFFF0ECE6),
      ),
      alignment: Alignment.center,
      child: isGroup
          ? Icon(
              Icons.groups_2_outlined,
              size: size * 0.5,
              color: const Color(0xFF8C672C),
            )
          : Text(
              chatInitials(label),
              style: TextStyle(
                color: AppColors.ink,
                fontSize: size * 0.34,
                fontWeight: FontWeight.w700,
              ),
            ),
    );

    if (provider == null) return fallback;
    return ClipOval(
      child: Image(
        image: provider,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
