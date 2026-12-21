import 'dart:convert';

import 'package:flutter/material.dart';

String chatInitials(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return '?';
  final parts = trimmed
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.length >= 2) {
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
  return trimmed.substring(0, trimmed.length >= 2 ? 2 : 1).toUpperCase();
}

String formatChatTime(DateTime? date) {
  if (date == null) return '';
  final local = date.toLocal();
  final now = DateTime.now();
  final sameDay =
      local.year == now.year &&
      local.month == now.month &&
      local.day == now.day;
  if (sameDay) {
    return '${_two(local.hour)}:${_two(local.minute)}';
  }
  final diff = now.difference(local);
  if (diff.inDays < 7) {
    return const [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ][local.weekday - 1];
  }
  return '${_two(local.day)}/${_two(local.month)}/${local.year}';
}

String formatMessageTime(DateTime? date) {
  if (date == null) return '';
  final local = date.toLocal();
  final now = DateTime.now();
  final sameDay =
      local.year == now.year &&
      local.month == now.month &&
      local.day == now.day;
  final time = '${_two(local.hour)}:${_two(local.minute)}';
  if (sameDay) return time;
  return '${_two(local.day)}/${_two(local.month)} $time';
}

String _two(int value) => value.toString().padLeft(2, '0');

/// Builds an image provider from a base64 data URI or an http(s) URL.

ImageProvider<Object>? chatImageProvider(String source) {
  final trimmed = source.trim();

  if (trimmed.isEmpty) return null;

  // Base64 image
  if (trimmed.startsWith('data:image')) {
    final comma = trimmed.indexOf(',');
    if (comma < 0) return null;

    try {
      return MemoryImage(
        base64Decode(trimmed.substring(comma + 1)),
      );
    } on FormatException {
      return null;
    }
  }

  // Resolve relative paths using the backend domain
  final Uri uri;

  if (trimmed.startsWith('http://') ||
      trimmed.startsWith('https://')) {
    uri = Uri.parse(trimmed);
  } else {
    uri = Uri.parse('https://api.saanbit.com')
        .resolve(trimmed);
  }

  return NetworkImage(uri.toString());
}

IconData chatTypeIcon(String type) {
  switch (type.toLowerCase()) {
    case 'image':
      return Icons.image_outlined;
    case 'video':
      return Icons.videocam_outlined;
    case 'audio':
    case 'voice':
      return Icons.audiotrack_outlined;
    case 'file':
    case 'document':
      return Icons.insert_drive_file_outlined;
    case 'poll':
      return Icons.poll_outlined;
    case 'contact':
      return Icons.contact_page_outlined;
    case 'event':
      return Icons.event_outlined;
    case 'greeting':
      return Icons.waving_hand_outlined;
    case 'design':
      return Icons.palette_outlined;
    default:
      return Icons.chat_bubble_outline_rounded;
  }
}
