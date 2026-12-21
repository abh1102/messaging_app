import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:messaging_app/features/auth/data/api_http_client.dart';
import 'package:messaging_app/features/chat/data/services/accept_message_request_service.dart';
import 'package:messaging_app/features/chat/data/services/add_group_members_service.dart';
import 'package:messaging_app/features/chat/data/services/archive_conversation_service.dart';
import 'package:messaging_app/features/chat/data/services/conversation_lock_service.dart';
import 'package:messaging_app/features/chat/data/services/create_group_service.dart';
import 'package:messaging_app/features/chat/data/services/create_private_chat_service.dart';
import 'package:messaging_app/features/chat/data/services/decline_message_request_service.dart';
import 'package:messaging_app/features/chat/data/services/dismiss_group_admin_service.dart';
import 'package:messaging_app/features/chat/data/services/edit_message_service.dart';
import 'package:messaging_app/features/chat/data/services/get_chat_media_service.dart';
import 'package:messaging_app/features/chat/data/services/get_conversations_service.dart';
import 'package:messaging_app/features/chat/data/services/get_declined_message_requests_service.dart';
import 'package:messaging_app/features/chat/data/services/get_message_requests_service.dart';
import 'package:messaging_app/features/chat/data/services/get_messages_service.dart';
import 'package:messaging_app/features/chat/data/services/get_poll_details_service.dart';
import 'package:messaging_app/features/chat/data/services/get_starred_messages_service.dart';
import 'package:messaging_app/features/chat/data/services/leave_group_service.dart';
import 'package:messaging_app/features/chat/data/services/make_group_admin_service.dart';
import 'package:messaging_app/features/chat/data/services/mark_conversation_read_service.dart';
import 'package:messaging_app/features/chat/data/services/mark_messages_opened_service.dart';
import 'package:messaging_app/features/chat/data/services/remove_group_member_service.dart';
import 'package:messaging_app/features/chat/data/services/send_message_service.dart';
import 'package:messaging_app/features/chat/data/services/update_group_service.dart';
import 'package:messaging_app/features/chat/data/services/vote_poll_service.dart';
import 'package:messaging_app/features/chat/domain/models/chat_models.dart';

void main() {
  test('chat services call their collection endpoints', () async {
    final requests = <http.Request>[];
    final api = ApiHttpClient(
      client: MockClient((request) async {
        requests.add(request);
        return http.Response('{}', 200);
      }),
    )..setAuthToken('chat-session');

    await GetConversationsService(api).call();
    await CreatePrivateChatService(api).call('bob');
    await GetMessagesService(api).call('conv-1', page: 2, limit: 25);
    await SendMessageService(
      api,
    ).call('conv-1', {'MessageType': 'text', 'Content': 'Hello!'});
    await EditMessageService(api).call('conv-1', 'msg-1', 'Edited text');
    await MarkConversationReadService(api).call('conv-1');
    await MarkMessagesOpenedService(api).call(['msg-1', 'msg-2']);
    await GetChatMediaService(api).call(
      type: 'files',
      sentBy: 'me',
      sortBy: 'oldest',
      conversationId: 'conv-1',
    );
    await GetStarredMessagesService(api).call();
    await VotePollService(api).call('msg-1', 1);
    await GetPollDetailsService(api).call('msg-1');
    await ArchiveConversationService(api).call('conv-1', isArchived: true);
    await ArchiveConversationService(
      api,
    ).call('conv-1', isArchived: false, all: true);
    await ConversationLockService(api).lock('conv-1', 'secret');
    await ConversationLockService(api).unlock('conv-1', 'secret');

    await GetMessageRequestsService(api).call();
    await GetDeclinedMessageRequestsService(api).call();
    await AcceptMessageRequestService(api).call('req-1');
    await DeclineMessageRequestService(api).call('req-2');

    await CreateGroupService(api).call({'GroupName': 'Design Team'});
    await UpdateGroupService(api).call('group-1', {'GroupName': 'Updated'});
    await AddGroupMembersService(api).call(
      'group-1',
      participantPhones: ['dave', 'eve'],
      allowReadOldMessages: true,
    );
    await RemoveGroupMemberService(api).call('group-1', 'user-9');
    await MakeGroupAdminService(api).call('group-1', 'user-9');
    await DismissGroupAdminService(api).call('group-1', 'user-9');
    await LeaveGroupService(api).call('group-1');

    expect(requests.map((request) => '${request.method} ${request.url.path}'), [
      'GET /v1/api/chat/conversations',
      'POST /v1/api/chat/private',
      'GET /v1/api/chat/conv-1/messages',
      'POST /v1/api/chat/conv-1/messages',
      'PUT /v1/api/chat/conv-1/messages/msg-1',
      'PUT /v1/api/chat/conv-1/read',
      'PUT /v1/api/chat/messages/open',
      'GET /v1/api/chat/media',
      'GET /v1/api/chat/messages/starred',
      'POST /v1/api/chat/messages/msg-1/poll/vote',
      'GET /v1/api/chat/messages/msg-1/poll',
      'PUT /v1/api/chat/conv-1/archive',
      'PUT /v1/api/chat/conv-1/archive',
      'POST /v1/api/chat/conv-1/lock',
      'DELETE /v1/api/chat/conv-1/lock',
      'GET /v1/api/chat/requests',
      'GET /v1/api/chat/requests/declined',
      'POST /v1/api/chat/requests/req-1/accept',
      'POST /v1/api/chat/requests/req-2/decline',
      'POST /v1/api/chat/group',
      'PATCH /v1/api/chat/group/group-1',
      'POST /v1/api/chat/group/group-1/members',
      'DELETE /v1/api/chat/group/group-1/members/user-9',
      'PUT /v1/api/chat/group/group-1/admin',
      'PUT /v1/api/chat/group/group-1/admin/dismiss',
      'POST /v1/api/chat/group/group-1/leave',
    ]);
    expect(requests.first.headers['authorization'], 'Bearer chat-session');

    Map<String, dynamic> body(int index) =>
        jsonDecode(requests[index].body) as Map<String, dynamic>;

    expect(body(1), {'Username': 'bob'});
    expect(requests[2].url.queryParameters, {'page': '2', 'limit': '25'});
    expect(body(3), {'MessageType': 'text', 'Content': 'Hello!'});
    expect(body(4), {'Content': 'Edited text'});
    expect(requests[5].url.path, '/v1/api/chat/conv-1/read');
    expect(body(6), {
      'messageIds': ['msg-1', 'msg-2'],
    });
    expect(requests[7].url.queryParameters, {
      'type': 'files',
      'sentBy': 'me',
      'sortBy': 'oldest',
      'conversationId': 'conv-1',
    });
    expect(body(9), {'optionIndex': 1});
    expect(body(11), {
      'conversationIds': ['conv-1'],
      'isArchived': true,
    });
    expect(body(12), {'all': true, 'isArchived': false});
    expect(body(13), {'Password': 'secret'});
    expect(body(14), {'Password': 'secret'});
    expect(body(17), isEmpty);
    expect(body(18), isEmpty);
    expect(body(19), {'GroupName': 'Design Team'});
    expect(body(20), {'GroupName': 'Updated'});
    expect(body(21), {
      'ParticipantPhones': ['dave', 'eve'],
      'AllowReadOldMessages': true,
    });
    expect(body(23), {'UserId': 'user-9'});
    expect(body(24), {'UserId': 'user-9'});
    expect(body(25), isEmpty);
  });

  test('chat models parse nested API payloads', () {
    final conversations = ChatConversation.listFrom({
      'data': {
        'conversations': [
          {
            '_id': 'conv-1',
            'isGroup': true,
            'groupName': 'Design Team',
            'lastMessage': {'Content': 'See you soon', 'MessageType': 'text'},
            'unreadCount': 3,
            'isArchived': false,
            'updatedAt': '2026-12-20T10:30:00.000Z',
          },
          {
            'conversationId': 'conv-2',
            'otherUser': {'Name': 'Bob', 'Username': 'bob'},
            'lastMessage': 'Hey there',
          },
        ],
      },
    });
    expect(conversations, hasLength(2));
    expect(conversations.first.title, 'Design Team');
    expect(conversations.first.isGroup, isTrue);
    expect(conversations.first.unreadCount, 3);
    expect(conversations.first.subtitle, 'See you soon');
    expect(conversations.first.lastActivityAt, isNotNull);
    expect(conversations.last.title, 'Bob');
    expect(conversations.last.isGroup, isFalse);

    final messages = ChatMessage.listFrom({
      'messages': [
        {
          '_id': 'msg-1',
          'MessageType': 'poll',
          'PollQuestion': 'When should we meet?',
          'PollOptions': ['10:00 AM', '2:00 PM'],
          'PollVotes': [2, 1],
          'PollMultipleAnswers': false,
        },
        {
          'messageId': 'msg-2',
          'MessageType': 'image',
          'Content': 'Caption',
          'MediaUrl': 'https://example.com/photo.png',
          'FileName': 'photo.png',
          'FileSize': '1 KB',
          'isEdited': true,
        },
      ],
    });
    expect(messages, hasLength(2));
    expect(messages.first.type, 'poll');
    expect(messages.first.poll?.question, 'When should we meet?');
    expect(messages.first.poll?.votesFor(0), 2);
    expect(messages.first.poll?.totalVotes, 3);
    expect(messages.last.mediaUrl, 'https://example.com/photo.png');
    expect(messages.last.fileName, 'photo.png');
    expect(messages.last.isEdited, isTrue);

    final requests = MessageRequest.listFrom({
      'requests': [
        {
          '_id': 'req-1',
          'sender': {'Name': 'Ravi', 'Username': 'ravi'},
          'lastMessage': 'Hi there',
        },
      ],
    });
    expect(requests.single.id, 'req-1');
    expect(requests.single.senderName, 'Ravi');
    expect(requests.single.username, 'ravi');
    expect(requests.single.preview, 'Hi there');
  });

  test('messages are ordered oldest-first for display', () {
    final apiOrdered = [
      {
        '_id': 'newest',
        'Content': 'Third',
        'CreatedAt': '2026-12-21T18:07:03.310Z',
      },
      {
        '_id': 'middle',
        'Content': 'Second',
        'CreatedAt': '2026-12-21T17:07:03.310Z',
      },
      {
        '_id': 'oldest',
        'Content': 'First',
        'CreatedAt': '2026-12-21T16:07:03.310Z',
      },
    ].map(ChatMessage.fromJson).toList();

    final ordered = ChatMessage.chronological(apiOrdered);
    expect(ordered.map((message) => message.id), [
      'oldest',
      'middle',
      'newest',
    ]);
  });
}
