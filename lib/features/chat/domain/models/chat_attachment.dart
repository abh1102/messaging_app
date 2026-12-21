/// A device file selected by the user and ready to be sent as a chat message.
class ChatAttachmentDraft {
  const ChatAttachmentDraft({
    required this.type,
    required this.mediaUrl,
    required this.fileName,
    required this.fileSize,
    required this.mimeType,
  });

  /// One of `image`, `video`, `audio` or `file`.
  final String type;

  /// A `data:<mime>;base64,...` URI of the picked file.
  final String mediaUrl;
  final String fileName;
  final String fileSize;
  final String mimeType;
}
