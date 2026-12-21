import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';

import '../../domain/models/chat_attachment.dart';

/// Maximum size for a device attachment encoded as a data URI.
const int maxChatAttachmentBytes = 15 * 1024 * 1024;

class ChatAttachmentPickException implements Exception {
  const ChatAttachmentPickException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Opens the device gallery/file picker for [type] (`image`, `video`, `audio`
/// or `file`) and returns the selection encoded as a data URI.
///
/// Image and video use the native gallery picker (which triggers the system
/// permission prompt when the platform requires one); audio and documents use
/// the system document picker. Returns `null` if the user cancels.
Future<ChatAttachmentDraft?> pickChatAttachment(String type) async {
  try {
    if (type == 'image' || type == 'video') {
      final picker = ImagePicker();
      final XFile? picked;
      if (type == 'image') {
        picked = await picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 1920,
          maxHeight: 1920,
          imageQuality: 85,
        );
      } else {
        picked = await picker.pickVideo(
          source: ImageSource.gallery,
          maxDuration: const Duration(minutes: 2),
        );
      }
      if (picked == null) return null;
      await _checkLength(await picked.length());
      final bytes = await picked.readAsBytes();
      final fallbackName =
          '${type}_${DateTime.now().millisecondsSinceEpoch}'
          '${type == 'video' ? '.mp4' : '.jpg'}';
      final name = picked.name.trim().isEmpty ? fallbackName : picked.name;
      final mime =
          picked.mimeType ??
          lookupMimeType(name, headerBytes: _headerBytes(bytes)) ??
          (type == 'video' ? 'video/mp4' : 'image/jpeg');
      return _encode(type: type, bytes: bytes, name: name, mime: mime);
    }

    final file = await FilePicker.pickFile(
      type: type == 'audio' ? FileType.audio : FileType.any,
    );
    if (file == null) return null;
    await _checkLength(await file.length());
    final bytes = await file.readAsBytes();
    final name = file.name.trim().isEmpty
        ? '${type}_${DateTime.now().millisecondsSinceEpoch}'
        : file.name;
    final mime =
        lookupMimeType(name, headerBytes: _headerBytes(bytes)) ??
        'application/octet-stream';
    return _encode(type: type, bytes: bytes, name: name, mime: mime);
  } on ChatAttachmentPickException {
    rethrow;
  } on PlatformException catch (error) {
    final code = error.code.toLowerCase();
    if (code.contains('denied') || code.contains('permission')) {
      throw const ChatAttachmentPickException(
        'Permission denied. Allow Saanbit access to your photos or files in '
        'settings and try again.',
      );
    }
    throw const ChatAttachmentPickException(
      'Could not open the device picker. Please try again.',
    );
  } on Object {
    throw const ChatAttachmentPickException(
      'Could not open the device picker. Please try again.',
    );
  }
}

Future<void> _checkLength(int? length) async {
  if (length != null && length > maxChatAttachmentBytes) {
    throw const ChatAttachmentPickException(
      'File is too large. Please choose a file under 15 MB.',
    );
  }
}

ChatAttachmentDraft _encode({
  required String type,
  required List<int> bytes,
  required String name,
  required String mime,
}) {
  if (bytes.isEmpty) {
    throw const ChatAttachmentPickException(
      'The selected file is empty. Please choose another one.',
    );
  }
  if (bytes.length > maxChatAttachmentBytes) {
    throw const ChatAttachmentPickException(
      'File is too large. Please choose a file under 15 MB.',
    );
  }
  return ChatAttachmentDraft(
    type: type,
    mediaUrl: 'data:$mime;base64,${base64Encode(bytes)}',
    fileName: name,
    fileSize: formatAttachmentSize(bytes.length),
    mimeType: mime,
  );
}

List<int> _headerBytes(List<int> bytes) =>
    bytes.length <= 12 ? bytes : bytes.sublist(0, 12);

String formatAttachmentSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(kb < 10 ? 1 : 0)} KB';
  final mb = kb / 1024;
  return '${mb.toStringAsFixed(mb < 10 ? 1 : 0)} MB';
}
