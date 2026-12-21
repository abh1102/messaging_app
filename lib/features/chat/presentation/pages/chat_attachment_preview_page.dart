import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/models/chat_models.dart';
import '../widgets/chat_formatters.dart';

/// Opens the full-screen preview for a message attachment.
Future<void> openChatMessagePreview(
  BuildContext context,
  ChatMessage message, {
  bool isMine = false,
  String senderName = '',
}) {
  return openChatAttachmentPreview(
    context,
    type: message.type,
    mediaUrl: message.mediaUrl,
    fileName: message.fileName,
    fileSize: message.fileSize,
    caption: message.content,
    senderName: senderName,
    createdAt: message.createdAt,
    isMine: isMine,
  );
}

/// Opens the attachment preview screen for a shared or received file.
Future<void> openChatAttachmentPreview(
  BuildContext context, {
  required String type,
  required String mediaUrl,
  String fileName = '',
  String fileSize = '',
  String caption = '',
  String senderName = '',
  DateTime? createdAt,
  bool isMine = false,
  String? messageId,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ChatAttachmentPreviewPage(
        type: type,
        mediaUrl: mediaUrl,
        fileName: fileName,
        fileSize: fileSize,
        caption: caption,
        senderName: senderName,
        createdAt: createdAt,
        isMine: isMine,
        messageId: messageId,
      ),
    ),
  );
}

class ChatAttachmentPreviewPage extends StatefulWidget {
  const ChatAttachmentPreviewPage({
    required this.type,
    required this.mediaUrl,
    this.fileName = '',
    this.fileSize = '',
    this.caption = '',
    this.senderName = '',
    this.createdAt,
    this.isMine = false,
    this.messageId,
    super.key,
  });

  final String type;
  final String mediaUrl;
  final String fileName;
  final String fileSize;
  final String caption;
  final String senderName;
  final DateTime? createdAt;
  final bool isMine;
  final String? messageId;

  @override
  State<ChatAttachmentPreviewPage> createState() =>
      _ChatAttachmentPreviewPageState();
}

class _ChatAttachmentPreviewPageState extends State<ChatAttachmentPreviewPage> {
  VideoPlayerController? _videoController;
  File? _tempFile;
  String? _playbackError;
  Future<String?>? _textPreview;

  String get _type => widget.type.trim().toLowerCase();

  bool get _isImage => _type == 'image';

  bool get _isPlayable => _type == 'video' || _type == 'audio';

  String get _displayName {
    final supplied = widget.fileName.trim();
    if (supplied.isNotEmpty) return supplied;
    final trimmedUrl = widget.mediaUrl.trim();
    if (trimmedUrl.startsWith('http://') || trimmedUrl.startsWith('https://')) {
      final segments = Uri.tryParse(trimmedUrl)?.pathSegments;
      if (segments != null && segments.isNotEmpty) {
        final last = segments.last.trim();
        if (last.isNotEmpty) return Uri.decodeComponent(last);
      }
    }
    return switch (_type) {
      'image' => 'Image',
      'video' => 'Video',
      'audio' => 'Audio',
      _ => 'File',
    };
  }

  @override
  void initState() {
    super.initState();
    if (_isPlayable) {
      final url = widget.mediaUrl.trim();
      if (url.isEmpty) {
        _playbackError = 'No $_type available to preview.';
      } else if (!url.startsWith('data:') &&
          !url.startsWith('http://') &&
          !url.startsWith('https://')) {
        _playbackError = 'This $_type link is not supported.';
      } else {
        _initPlayback(url);
      }
    } else if (_type == 'file') {
      _textPreview = _loadTextPreview();
    }
  }

  @override
  void dispose() {
    final controller = _videoController;
    _videoController = null;
    controller?.dispose();
    final tempFile = _tempFile;
    _tempFile = null;
    if (tempFile != null && tempFile.existsSync()) {
      try {
        tempFile.deleteSync();
      } on Object {
        // Temporary preview files are best-effort cleanup.
      }
    }
    super.dispose();
  }

  Future<void> _initPlayback(String url) async {
    try {
      final VideoPlayerController controller;
      if (url.startsWith('data:')) {
        final decoded = _decodeDataUri(url);
        if (decoded == null) {
          throw const FormatException('Invalid media data.');
        }
        final extension = _extensionFor(decoded.mime, _displayName);
        final name =
            'saanbit_preview_${DateTime.now().microsecondsSinceEpoch}.$extension';
        final file = File('${Directory.systemTemp.path}/$name');
        await file.writeAsBytes(decoded.bytes, flush: true);
        _tempFile = file;
        controller = VideoPlayerController.file(file);
      } else {
        controller = VideoPlayerController.networkUrl(Uri.parse(url));
      }
      _videoController = controller;
      await controller.initialize();
      await controller.setLooping(false);
      if (!mounted) return;
      setState(() {});
    } on Object {
      if (!mounted) return;
      setState(() {
        _playbackError = 'Could not preview this $_type.';
      });
    }
  }

  Future<String?> _loadTextPreview() async {
    final url = widget.mediaUrl.trim();
    if (url.isEmpty || !_looksLikeText(url, _displayName)) return null;
    if (!url.startsWith('data:')) return null;
    try {
      final decoded = _decodeDataUri(url);
      if (decoded == null) return null;
      const maxBytes = 200 * 1024;
      final bytes = decoded.bytes.length > maxBytes
          ? decoded.bytes.sublist(0, maxBytes)
          : decoded.bytes;
      var text = utf8.decode(bytes, allowMalformed: true);
      if (text.trim().isEmpty) return 'This file is empty.';
      if (decoded.bytes.length > maxBytes || text.length > 20000) {
        if (text.length > 20000) text = text.substring(0, 20000);
        text = '$text\n\n…';
      }
      return text;
    } on Object {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isImage || _isPlayable) {
      return _buildMediaScaffold(context);
    }
    return _buildFileScaffold(context);
  }

  Widget _buildMediaScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D141D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D141D),
        foregroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              [
                _typeLabel(_type),
                if (widget.fileSize.trim().isNotEmpty) widget.fileSize.trim(),
              ].join(' · '),
              style: const TextStyle(
                color: Color(0xFFB7C2D0),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(child: _isImage ? _buildImageView() : _buildPlaybackView()),
          if (widget.caption.trim().isNotEmpty ||
              widget.senderName.trim().isNotEmpty ||
              widget.createdAt != null)
            _buildMediaFooter(),
        ],
      ),
    );
  }

  Widget _buildImageView() {
    final provider = chatImageProvider(widget.mediaUrl);
    if (provider == null) {
      return _MediaFallback(
        icon: Icons.broken_image_outlined,
        title: 'Image preview unavailable',
        subtitle: widget.mediaUrl.trim().isEmpty
            ? 'This message has no image data.'
            : 'The image link could not be opened.',
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        return InteractiveViewer(
          minScale: 1,
          maxScale: 5,
          clipBehavior: Clip.none,
          child: SizedBox(
            width: width,
            height: height,
            child: Image(
              image: provider,
              fit: BoxFit.contain,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFFE9C89F)),
                );
              },
              errorBuilder: (_, _, _) => const _MediaFallback(
                icon: Icons.broken_image_outlined,
                title: 'Could not load image',
                subtitle: 'The image may be damaged or unavailable.',
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlaybackView() {
    final error = _playbackError;
    if (error != null) {
      return _MediaFallback(
        icon: _type == 'audio'
            ? Icons.audiotrack_outlined
            : Icons.videocam_off_outlined,
        title: '${_typeLabel(_type)} preview unavailable',
        subtitle: error,
      );
    }
    final controller = _videoController;
    if (controller == null) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFE9C89F)),
      );
    }
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        if (value.hasError) {
          return _MediaFallback(
            icon: Icons.error_outline_rounded,
            title: 'Could not play this ${_typeLabel(_type).toLowerCase()}',
            subtitle: 'The media may be damaged or use an unsupported format.',
          );
        }
        if (!value.isInitialized) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFFE9C89F)),
          );
        }
        return Center(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () =>
                      value.isPlaying ? controller.pause() : controller.play(),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (_type == 'audio')
                        Container(
                          width: 190,
                          height: 190,
                          decoration: BoxDecoration(
                            color: const Color(0xFF182433),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF8C672C),
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.audiotrack_rounded,
                            size: 84,
                            color: Color(0xFFE9C89F),
                          ),
                        )
                      else
                        AspectRatio(
                          aspectRatio: value.aspectRatio <= 0
                              ? 16 / 9
                              : value.aspectRatio,
                          child: VideoPlayer(controller),
                        ),
                      if (!value.isPlaying)
                        Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            color: Color(0xAA0D141D),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                VideoProgressIndicator(
                  controller,
                  allowScrubbing: true,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  colors: const VideoProgressColors(
                    playedColor: Color(0xFFE9C89F),
                    bufferedColor: Color(0xFF526176),
                    backgroundColor: Color(0xFF2A3645),
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      tooltip: value.isPlaying ? 'Pause' : 'Play',
                      onPressed: () => value.isPlaying
                          ? controller.pause()
                          : controller.play(),
                      icon: Icon(
                        value.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${_formatDuration(value.position)} / '
                        '${_formatDuration(value.duration)}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFFB7C2D0),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (value.isInitialized)
                      IconButton(
                        tooltip: value.volume > 0 ? 'Mute' : 'Unmute',
                        onPressed: () =>
                            controller.setVolume(value.volume > 0 ? 0 : 1),
                        icon: Icon(
                          value.volume > 0
                              ? Icons.volume_up_rounded
                              : Icons.volume_off_rounded,
                          color: Colors.white,
                        ),
                      )
                    else
                      const SizedBox(width: 48),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMediaFooter() {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        decoration: const BoxDecoration(
          color: Color(0xFF131D2A),
          border: Border(top: BorderSide(color: Color(0xFF263241))),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.caption.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  widget.caption.trim(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
              ),
            Row(
              children: [
                const Icon(
                  Icons.person_outline_rounded,
                  size: 15,
                  color: Color(0xFF9AA8B8),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    _senderLabel(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFB7C2D0),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (widget.createdAt != null)
                  Text(
                    _formatDateTime(widget.createdAt!),
                    style: const TextStyle(
                      color: Color(0xFF9AA8B8),
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileScaffold(BuildContext context) {
    final name = _displayName;
    final mediaUrl = widget.mediaUrl.trim();
    return Scaffold(
      backgroundColor: const Color(0xFFF7F2EA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 24, 18, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFEDE7DD)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0E7DA),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Icon(
                      chatTypeIcon(_type),
                      size: 42,
                      color: const Color(0xFF8C672C),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _InfoChip(label: _typeLabel(_type)),
                      if (widget.fileSize.trim().isNotEmpty)
                        _InfoChip(label: widget.fileSize.trim()),
                      _InfoChip(label: widget.isMine ? 'Sent' : 'Received'),
                    ],
                  ),
                  if (widget.caption.trim().isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9F6F1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.caption.trim(),
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFEDE7DD)),
              ),
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.person_outline_rounded,
                    label: 'From',
                    value: _senderLabel(),
                  ),
                  if (widget.createdAt != null)
                    _DetailRow(
                      icon: Icons.schedule_outlined,
                      label: 'Time',
                      value: _formatDateTime(widget.createdAt!),
                    ),
                  _DetailRow(
                    icon: mediaUrl.isEmpty
                        ? Icons.link_off_rounded
                        : Icons.link_rounded,
                    label: 'Status',
                    value: mediaUrl.isEmpty
                        ? 'File link unavailable'
                        : 'Ready to preview',
                  ),
                  if (widget.messageId != null &&
                      widget.messageId!.trim().isNotEmpty)
                    _DetailRow(
                      icon: Icons.tag_rounded,
                      label: 'Message ID',
                      value: widget.messageId!.trim(),
                    ),
                ],
              ),
            ),
            if (_type == 'file') ...[
              const SizedBox(height: 14),
              _buildFileTextPreview(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFileTextPreview() {
    final future = _textPreview;
    return FutureBuilder<String?>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        final text = snapshot.data;
        if (text == null || text.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEDE7DD)),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 20,
                  color: Color(0xFF8C672C),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'In-app preview is not available for this file type.',
                    style: TextStyle(
                      color: Color(0xFF526176),
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEDE7DD)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.article_outlined,
                    size: 18,
                    color: Color(0xFF8C672C),
                  ),
                  SizedBox(width: 7),
                  Text(
                    'Preview',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SelectableText(
                text,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _senderLabel() {
    final sender = widget.senderName.trim();
    if (sender.isNotEmpty) return sender;
    return widget.isMine ? 'You' : 'Saanbit user';
  }
}

class _MediaFallback extends StatelessWidget {
  const _MediaFallback({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: const Color(0xFF8A98A8)),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFB7C2D0), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F0E5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2D3BC)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF6B5435),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 19, color: const Color(0xFF8C672C)),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF7B8794),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _typeLabel(String type) {
  if (type.isEmpty) return 'File';
  return '${type[0].toUpperCase()}${type.substring(1)}';
}

String _formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (hours > 0) return '$hours:$minutes:$seconds';
  return '$minutes:$seconds';
}

String _formatDateTime(DateTime date) {
  final local = date.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}/${local.year} '
      '${two(local.hour)}:${two(local.minute)}';
}

class _DecodedDataUri {
  const _DecodedDataUri(this.mime, this.bytes);
  final String mime;
  final List<int> bytes;
}

_DecodedDataUri? _decodeDataUri(String uri) {
  if (!uri.startsWith('data:')) return null;
  final comma = uri.indexOf(',');
  if (comma < 0) return null;
  final header = uri.substring(5, comma);
  final payload = uri.substring(comma + 1);
  final isBase64 = header.toLowerCase().contains(';base64');
  final mime = header.split(';').first.trim().toLowerCase();
  final bytes = isBase64
      ? base64Decode(payload)
      : utf8.encode(Uri.decodeComponent(payload));
  return _DecodedDataUri(mime, bytes);
}

String _extensionFor(String mime, String fileName) {
  final dot = fileName.lastIndexOf('.');
  if (dot >= 0 && dot < fileName.length - 1) {
    final candidate = fileName.substring(dot + 1).toLowerCase();
    if (RegExp(r'^[a-z0-9]{1,5}$').hasMatch(candidate)) return candidate;
  }
  return switch (mime) {
    'video/mp4' => 'mp4',
    'video/quicktime' => 'mov',
    'video/webm' => 'webm',
    'video/3gpp' => '3gp',
    'audio/mpeg' => 'mp3',
    'audio/mp4' => 'm4a',
    'audio/wav' || 'audio/x-wav' => 'wav',
    'audio/ogg' => 'ogg',
    'audio/aac' => 'aac',
    _ => 'mp4',
  };
}

bool _looksLikeText(String url, String fileName) {
  final lowerName = fileName.toLowerCase();
  final dot = lowerName.lastIndexOf('.');
  if (dot >= 0 && dot < lowerName.length - 1) {
    final extension = lowerName.substring(dot + 1);
    const textExtensions = {
      'txt',
      'md',
      'csv',
      'tsv',
      'json',
      'xml',
      'yaml',
      'yml',
      'log',
      'ini',
      'html',
      'htm',
      'css',
      'js',
      'dart',
      'sql',
    };
    if (textExtensions.contains(extension)) return true;
  }
  if (!url.startsWith('data:')) return false;
  final comma = url.indexOf(',');
  if (comma < 0) return false;
  final header = url.substring(5, comma).toLowerCase();
  return header.startsWith('text/') ||
      header.contains('json') ||
      header.contains('xml') ||
      header.contains('yaml') ||
      header.contains('javascript');
}
