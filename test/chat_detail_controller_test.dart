import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:messaging_app/core/storage/session_store.dart';
import 'package:messaging_app/core/theme/app_theme.dart';
import 'package:messaging_app/features/account/data/services/get_user_profile_service.dart';
import 'package:messaging_app/features/auth/data/api_http_client.dart';
import 'package:messaging_app/features/chat/data/services/archive_conversation_service.dart';
import 'package:messaging_app/features/chat/data/services/conversation_lock_service.dart';
import 'package:messaging_app/features/chat/data/services/edit_message_service.dart';
import 'package:messaging_app/features/chat/data/services/get_messages_service.dart';
import 'package:messaging_app/features/chat/data/services/get_poll_details_service.dart';
import 'package:messaging_app/features/chat/data/services/leave_group_service.dart';
import 'package:messaging_app/features/chat/data/services/mark_conversation_read_service.dart';
import 'package:messaging_app/features/chat/data/services/mark_messages_opened_service.dart';
import 'package:messaging_app/features/chat/data/services/send_message_service.dart';
import 'package:messaging_app/features/chat/data/services/vote_poll_service.dart';
import 'package:messaging_app/features/chat/domain/models/chat_attachment.dart';
import 'package:messaging_app/features/chat/presentation/controllers/chat_detail_controller.dart';
import 'package:messaging_app/features/chat/presentation/widgets/chat_dialog_style.dart';

ChatDetailController _controllerFor(ApiHttpClient api) {
  return ChatDetailController(
    getMessages: GetMessagesService(api),
    sendMessage: SendMessageService(api),
    editMessage: EditMessageService(api),
    markRead: MarkConversationReadService(api),
    markOpened: MarkMessagesOpenedService(api),
    votePoll: VotePollService(api),
    getPollDetails: GetPollDetailsService(api),
    archiveConversation: ArchiveConversationService(api),
    conversationLock: ConversationLockService(api),
    leaveGroup: LeaveGroupService(api),
    getProfile: GetUserProfileService(api),
  );
}

const _attachment = ChatAttachmentDraft(
  type: 'image',
  mediaUrl: 'data:image/png;base64,AAAA',
  fileName: 'photo.png',
  fileSize: '3 B',
  mimeType: 'image/png',
);

void main() {
  test('staged attachment is sent with its caption and cleared', () async {
    final requests = <http.Request>[];
    final api = ApiHttpClient(
      client: MockClient((request) async {
        requests.add(request);
        if (request.method == 'POST' &&
            request.url.path.endsWith('/messages')) {
          return http.Response(
            jsonEncode({
              'Success': true,
              'Data': {
                '_id': 'msg-1',
                'MessageType': 'image',
                'Content': 'Look at this',
                'MediaUrl': _attachment.mediaUrl,
                'FileName': 'photo.png',
                'FileSize': '3 B',
              },
            }),
            200,
          );
        }
        return http.Response('{}', 200);
      }),
    );

    final controller = _controllerFor(api)
      ..conversationId.value = 'conv-1'
      ..composer.text = 'Look at this'
      ..setPendingAttachment(_attachment);

    expect(controller.pendingAttachment.value, same(_attachment));
    await controller.sendPendingAttachment();

    expect(requests, hasLength(1));
    expect(jsonDecode(requests.single.body), {
      'MessageType': 'image',
      'Content': 'Look at this',
      'MediaUrl': _attachment.mediaUrl,
      'FileName': 'photo.png',
      'FileSize': '3 B',
    });
    expect(controller.pendingAttachment.value, isNull);
    expect(controller.composer.text, isEmpty);
    expect(controller.messages.single.id, 'msg-1');
    expect(controller.messages.single.type, 'image');
    expect(controller.isSending.value, isFalse);
    controller.onClose();
  });

  test('messages are cached and restored when the API is offline', () async {
    Get.reset();
    final store = MemorySessionStore();
    Get.put<SessionStore>(store);
    final api = ApiHttpClient(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/messages')) {
          return http.Response(
            jsonEncode({
              'Success': true,
              'Data': [
                {
                  '_id': 'm-new',
                  'MessageType': 'text',
                  'Content': 'Newer',
                  'CreatedAt': '2026-12-22T10:05:00Z',
                },
                {
                  '_id': 'm-old',
                  'MessageType': 'text',
                  'Content': 'Older',
                  'CreatedAt': '2026-12-22T10:00:00Z',
                },
              ],
            }),
            200,
          );
        }
        return http.Response('{}', 200);
      }),
    );
    final controller = _controllerFor(api)..conversationId.value = 'conv-cache';

    await controller.loadMessages();
    await Future<void>.delayed(Duration.zero);

    expect(controller.messages.map((message) => message.content).toList(), [
      'Older',
      'Newer',
    ]);
    final cached = await store.readCache('chat.messages.conv-cache');
    expect(cached, isNotNull);
    expect(cached, contains('Older'));
    controller.onClose();

    final offlineApi = ApiHttpClient(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({'Success': false, 'Message': 'Offline'}),
          503,
        ),
      ),
    );
    final restored = _controllerFor(offlineApi)
      ..conversationId.value = 'conv-cache';
    await restored.loadMessages();
    await Future<void>.delayed(Duration.zero);

    expect(restored.messages.map((message) => message.content).toList(), [
      'Older',
      'Newer',
    ]);
    expect(restored.errorMessage.value, 'Offline');
    restored.onClose();
    Get.reset();
  });

  testWidgets('failed attachment send keeps the draft in the composer', (
    tester,
  ) async {
    await tester.pumpWidget(const GetMaterialApp(home: SizedBox()));
    final api = ApiHttpClient(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({'Success': false, 'Message': 'Upload failed'}),
          500,
        ),
      ),
    );
    final controller = _controllerFor(api)
      ..conversationId.value = 'conv-1'
      ..composer.text = 'Retry caption'
      ..setPendingAttachment(_attachment);

    await controller.sendPendingAttachment();
    await tester.pump();

    expect(controller.pendingAttachment.value, same(_attachment));
    expect(controller.composer.text, 'Retry caption');
    expect(controller.isSending.value, isFalse);
    expect(controller.messages, isEmpty);

    Get.closeAllSnackbars();
    await tester.pumpAndSettle();
    controller.onClose();
  });

  testWidgets('chat dialogs are light themed with readable label colors', (
    tester,
  ) async {
    late ThemeData dialogTheme;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
        home: Builder(
          builder: (context) => Scaffold(
            body: chatDialogThemeChild(
              context,
              Builder(
                builder: (innerContext) {
                  dialogTheme = Theme.of(innerContext);
                  return const AlertDialog(
                    title: Text('Send'),
                    content: TextField(
                      decoration: InputDecoration(labelText: 'Message'),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    expect(dialogTheme.brightness, Brightness.light);
    expect(dialogTheme.colorScheme.onSurface, AppColors.ink);
    expect(dialogTheme.textTheme.bodyMedium?.color, AppColors.ink);
    expect(
      dialogTheme.textButtonTheme.style?.foregroundColor?.resolve({}),
      const Color(0xFF526176),
    );
    expect(
      dialogTheme.inputDecorationTheme.labelStyle?.color,
      const Color(0xFF526176),
    );
  });
}
