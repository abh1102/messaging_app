import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:messaging_app/features/chat/domain/models/chat_models.dart';
import 'package:messaging_app/features/chat/presentation/pages/chat_attachment_preview_page.dart';
import 'package:messaging_app/features/chat/presentation/widgets/chat_attachment_picker.dart';
import 'package:messaging_app/features/chat/presentation/widgets/chat_message_bubble.dart';

const _tinyPng =
    'data:image/png;base64,'
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk'
    '+A8AAQUBAScY42YAAAAASUVORK5CYII=';

void main() {
  testWidgets('poll bubble shows the question, options and vote share', (
    tester,
  ) async {
    final message = ChatMessage.fromJson({
      '_id': 'poll-1',
      'MessageType': 'poll',
      'PollQuestion': 'When should we meet?',
      'PollOptions': ['10:00 AM', '2:00 PM'],
      'PollVotes': [2, 1],
      'PollMultipleAnswers': false,
      'CreatedAt': '2026-12-21T18:07:03.310Z',
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: ChatMessageBubble(message: message, isMine: false),
        ),
      ),
    );

    expect(find.text('POLL'), findsOneWidget);
    expect(find.text('When should we meet?'), findsOneWidget);
    expect(find.text('10:00 AM'), findsOneWidget);
    expect(find.text('2:00 PM'), findsOneWidget);
    expect(find.text('67%'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
    expect(find.text('3 votes'), findsOneWidget);
  });

  testWidgets('event bubble shows a visible calendar tile and schedule', (
    tester,
  ) async {
    final message = ChatMessage.fromJson({
      '_id': 'event-1',
      'MessageType': 'event',
      'EventTitle': 'Team lunch',
      'EventDate': '2026-12-25',
      'EventTime': '13:30',
      'CreatedAt': '2026-12-21T18:07:03.310Z',
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: ChatMessageBubble(message: message, isMine: false),
        ),
      ),
    );

    expect(find.text('EVENT'), findsOneWidget);
    expect(find.text('DEC'), findsOneWidget);
    expect(find.text('25'), findsOneWidget);
    expect(find.text('Team lunch'), findsOneWidget);
    expect(find.text('2026-12-25 · 13:30'), findsOneWidget);
    expect(find.byIcon(Icons.calendar_month_outlined), findsOneWidget);
  });

  test('attachment sizes are formatted for display', () {
    expect(formatAttachmentSize(512), '512 B');
    expect(formatAttachmentSize(2048), '2.0 KB');
    expect(formatAttachmentSize(5 * 1024 * 1024), '5.0 MB');
  });

  testWidgets('tapping an image or file bubble opens its preview', (
    tester,
  ) async {
    final image = ChatMessage.fromJson({
      '_id': 'image-1',
      'MessageType': 'image',
      'MediaUrl': _tinyPng,
      'FileName': 'photo.png',
      'FileSize': '1 KB',
    });
    final file = ChatMessage.fromJson({
      '_id': 'file-1',
      'MessageType': 'file',
      'MediaUrl': 'data:text/plain;base64,SGVsbG8=',
      'FileName': 'notes.txt',
      'FileSize': '5 B',
    });
    var imageTapped = 0;
    var fileTapped = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              ChatMessageBubble(
                message: image,
                isMine: false,
                onOpenMedia: () => imageTapped++,
              ),
              ChatMessageBubble(
                message: file,
                isMine: false,
                onOpenMedia: () => fileTapped++,
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.byType(Image));
    await tester.pump();
    expect(imageTapped, 1);

    await tester.tap(find.text('notes.txt'));
    await tester.pump();
    expect(fileTapped, 1);
  });

  testWidgets('image preview page shows a zoomable image', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ChatAttachmentPreviewPage(
          type: 'image',
          mediaUrl: _tinyPng,
          fileName: 'photo.png',
          fileSize: '1 KB',
          caption: 'Look at this',
          senderName: 'Ravi',
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('photo.png'), findsOneWidget);
    expect(find.text('Image · 1 KB'), findsOneWidget);
    expect(find.text('Look at this'), findsOneWidget);
    expect(find.text('Ravi'), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('file preview page shows details and text contents', (
    tester,
  ) async {
    final data = base64Encode(utf8.encode('Hello preview notes'));
    await tester.pumpWidget(
      MaterialApp(
        home: ChatAttachmentPreviewPage(
          type: 'file',
          mediaUrl: 'data:text/plain;base64,$data',
          fileName: 'notes.txt',
          fileSize: '19 B',
          caption: 'Meeting notes',
          senderName: 'Ravi',
          createdAt: DateTime(2026, 12, 22, 10, 30),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('notes.txt'), findsWidgets);
    expect(find.text('Meeting notes'), findsOneWidget);
    expect(find.text('Ravi'), findsOneWidget);
    expect(find.text('19 B'), findsOneWidget);
    expect(find.text('Hello preview notes'), findsOneWidget);
    expect(find.text('In-app preview'), findsNothing);
  });

  testWidgets('video preview page reports missing media clearly', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ChatAttachmentPreviewPage(
          type: 'video',
          mediaUrl: '',
          fileName: 'clip.mp4',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('clip.mp4'), findsOneWidget);
    expect(find.text('Video preview unavailable'), findsOneWidget);
    expect(find.text('No video available to preview.'), findsOneWidget);
  });
}
