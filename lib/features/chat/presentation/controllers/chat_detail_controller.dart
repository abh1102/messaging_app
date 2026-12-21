import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/storage/local_cache.dart';
import '../../../account/data/services/get_user_profile_service.dart';
import '../../../auth/data/api_http_client.dart';
import '../../data/services/archive_conversation_service.dart';
import '../../data/services/conversation_lock_service.dart';
import '../../data/services/edit_message_service.dart';
import '../../data/services/get_messages_service.dart';
import '../../data/services/get_poll_details_service.dart';
import '../../data/services/leave_group_service.dart';
import '../../data/services/mark_conversation_read_service.dart';
import '../../data/services/mark_messages_opened_service.dart';
import '../../data/services/send_message_service.dart';
import '../../data/services/vote_poll_service.dart';
import '../../domain/models/chat_attachment.dart';
import '../../domain/models/chat_models.dart';
import 'chats_controller.dart';

class ChatDetailController extends GetxController {
  ChatDetailController({
    GetMessagesService? getMessages,
    SendMessageService? sendMessage,
    EditMessageService? editMessage,
    MarkConversationReadService? markRead,
    MarkMessagesOpenedService? markOpened,
    VotePollService? votePoll,
    GetPollDetailsService? getPollDetails,
    ArchiveConversationService? archiveConversation,
    ConversationLockService? conversationLock,
    LeaveGroupService? leaveGroup,
    GetUserProfileService? getProfile,
    this.limit = 50,
  }) : _getMessages = getMessages ?? Get.find<GetMessagesService>(),
       _sendMessage = sendMessage ?? Get.find<SendMessageService>(),
       _editMessage = editMessage ?? Get.find<EditMessageService>(),
       _markRead = markRead ?? Get.find<MarkConversationReadService>(),
       _markOpened = markOpened ?? Get.find<MarkMessagesOpenedService>(),
       _votePoll = votePoll ?? Get.find<VotePollService>(),
       _getPollDetails = getPollDetails ?? Get.find<GetPollDetailsService>(),
       _archiveConversation =
           archiveConversation ?? Get.find<ArchiveConversationService>(),
       _conversationLock =
           conversationLock ?? Get.find<ConversationLockService>(),
       _leaveGroup = leaveGroup ?? Get.find<LeaveGroupService>(),
       _getProfile = getProfile ?? Get.find<GetUserProfileService>();

  final GetMessagesService _getMessages;
  final SendMessageService _sendMessage;
  final EditMessageService _editMessage;
  final MarkConversationReadService _markRead;
  final MarkMessagesOpenedService _markOpened;
  final VotePollService _votePoll;
  final GetPollDetailsService _getPollDetails;
  final ArchiveConversationService _archiveConversation;
  final ConversationLockService _conversationLock;
  final LeaveGroupService _leaveGroup;
  final GetUserProfileService _getProfile;

  final conversationId = ''.obs;
  final title = ''.obs;
  final isGroup = false.obs;
  final messages = <ChatMessage>[].obs;
  final currentUserId = ''.obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final isSending = false.obs;
  final isActionBusy = false.obs;
  final isPickingAttachment = false.obs;
  final pendingAttachment = Rxn<ChatAttachmentDraft>();
  final hasMore = true.obs;
  final errorMessage = ''.obs;
  final composer = TextEditingController();

  final int limit;
  int page = 1;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      conversationId.value = (args['conversationId'] ?? args['id'] ?? '')
          .toString();
      title.value = (args['title'] ?? '').toString();
      isGroup.value = args['isGroup'] == true;
    }
    unawaited(_loadCurrentUser());
    loadMessages();
  }

  String _messagesCacheKey(String conversationId) =>
      'chat.messages.$conversationId';

  Future<void> _loadCurrentUser() async {
    final cached = await LocalCache.readMap('account.profile');
    final cachedId = _extractUserId(cached);
    if (cachedId.isNotEmpty) {
      currentUserId.value = cachedId;
      return;
    }
    try {
      final profile = await _getProfile.call();
      currentUserId.value = _extractUserId(profile);
      if (currentUserId.value.isNotEmpty) {
        unawaited(LocalCache.write('account.profile', profile));
      }
    } on Object {
      // Sender highlighting is best-effort.
    }
  }

  String _extractUserId(Map<String, dynamic>? profile) {
    if (profile == null) return '';
    final user = ChatJson.object(profile, const ['user', 'User']);
    final data = ChatJson.object(profile, const [
      'data',
      'Data',
      'result',
      'Result',
    ]);
    final source = user.isNotEmpty ? user : (data.isNotEmpty ? data : profile);
    var id = ChatJson.directText(source, const [
      '_id',
      'id',
      'userId',
      'UserId',
    ]);
    if (id.isEmpty) {
      id = ChatJson.text(source, const ['_id', 'id', 'userId', 'UserId']);
    }
    return id;
  }

  Future<void> loadMessages({bool reset = true}) async {
    if (reset) {
      page = 1;
      hasMore.value = true;
      await _restoreCachedMessages();
    }
    await _fetchMessages(targetPage: page, replace: true);
  }

  Future<void> _restoreCachedMessages() async {
    final id = conversationId.value;
    if (id.isEmpty || messages.isNotEmpty) return;
    final cached = await LocalCache.readList(_messagesCacheKey(id));
    if (cached == null || cached.isEmpty) return;
    messages.assignAll(ChatMessage.listFrom({'items': cached}));
  }

  Future<void> _persistMessages() async {
    final id = conversationId.value;
    if (id.isEmpty) return;
    await LocalCache.write(
      _messagesCacheKey(id),
      messages.map((message) => message.raw).toList(),
    );
  }

  Future<void> loadMoreMessages() async {
    if (!hasMore.value || isLoading.value || isLoadingMore.value) return;
    final targetPage = page + 1;
    final succeeded = await _fetchMessages(
      targetPage: targetPage,
      replace: false,
    );
    if (succeeded) page = targetPage;
  }

  Future<bool> _fetchMessages({
    required int targetPage,
    required bool replace,
  }) async {
    if (conversationId.value.isEmpty) {
      errorMessage.value = 'Conversation not found.';
      return false;
    }
    if (messages.isEmpty) {
      isLoading.value = true;
    } else if (!replace) {
      isLoadingMore.value = true;
    }
    errorMessage.value = '';
    try {
      final response = await _getMessages.call(
        conversationId.value,
        page: targetPage,
        limit: limit,
      );
      final fetched = ChatMessage.chronological(ChatMessage.listFrom(response));
      if (replace) {
        messages.assignAll(fetched);
      } else {
        // Older pages arrive newest-first; keep them before existing messages
        // and skip any overlap with already-loaded messages.
        final existingIds = messages
            .map((message) => message.id)
            .where((id) => id.isNotEmpty)
            .toSet();
        final older = fetched.where(
          (message) => message.id.isEmpty || !existingIds.contains(message.id),
        );
        messages.insertAll(0, older);
      }
      hasMore.value = fetched.length >= limit;
      unawaited(_persistMessages());
      unawaited(_acknowledgeMessages());
      return true;
    } on Object catch (error) {
      errorMessage.value = _message(error);
      return false;
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> _acknowledgeMessages() async {
    final id = conversationId.value;
    if (id.isEmpty) return;
    try {
      await _markRead.call(id);
    } on Object {
      // Read receipts are best-effort.
    }
    final openedIds = messages
        .where((message) => message.id.isNotEmpty && !isMine(message))
        .map((message) => message.id)
        .toList();
    if (openedIds.isEmpty) return;
    try {
      await _markOpened.call(openedIds);
    } on Object {
      // Delivery/read receipts are best-effort.
    }
  }

  bool isMine(ChatMessage message) {
    final me = currentUserId.value;
    if (me.isNotEmpty && message.senderId.isNotEmpty) {
      return me == message.senderId;
    }
    final flag =
        message.raw['isMine'] ?? message.raw['isSender'] ?? message.raw['mine'];
    return flag == true;
  }

  Future<bool> sendMessage(Map<String, dynamic> payload) async {
    if (isSending.value) return false;
    final id = conversationId.value;
    if (id.isEmpty) {
      _showMessage('Conversation not found.');
      return false;
    }
    isSending.value = true;
    try {
      final response = await _sendMessage.call(id, payload);
      final created = ChatMessage.singleFrom(response);
      if (created != null) {
        messages.add(created);
        unawaited(_persistMessages());
      } else {
        await _fetchMessages(targetPage: 1, replace: true);
        page = 1;
      }
      return true;
    } on Object catch (error) {
      _showMessage(_message(error));
      return false;
    } finally {
      isSending.value = false;
    }
  }

  Future<void> sendText() async {
    if (pendingAttachment.value != null) {
      await sendPendingAttachment();
      return;
    }
    final content = composer.text.trim();
    if (content.isEmpty) return;
    final sent = await sendMessage({
      'MessageType': 'text',
      'Content': content,
      'Category': 'basic',
    });
    if (sent) composer.clear();
  }

  void setPendingAttachment(ChatAttachmentDraft attachment) {
    pendingAttachment.value = attachment;
  }

  void clearPendingAttachment() {
    pendingAttachment.value = null;
  }

  /// Sends the file staged in the composer, using the composer text as its
  /// optional caption. The draft stays staged if sending fails so it can be
  /// retried.
  Future<void> sendPendingAttachment() async {
    final attachment = pendingAttachment.value;
    if (attachment == null) return;
    final sent = await _send(
      messageType: attachment.type,
      mediaUrl: attachment.mediaUrl,
      content: composer.text,
      fileName: attachment.fileName,
      fileSize: attachment.fileSize,
    );
    if (sent) {
      pendingAttachment.value = null;
      composer.clear();
    }
  }

  Future<bool> sendMedia({
    required String messageType,
    required String mediaUrl,
    String content = '',
    String fileName = '',
    String fileSize = '',
  }) {
    if (mediaUrl.trim().isEmpty) {
      _showMessage('Media URL or data URI is required.');
      return Future.value(false);
    }
    return _send(
      messageType: messageType,
      mediaUrl: mediaUrl,
      content: content,
      fileName: fileName,
      fileSize: fileSize,
    );
  }

  Future<bool> _send({
    required String messageType,
    required String mediaUrl,
    required String content,
    required String fileName,
    required String fileSize,
  }) {
    return sendMessage({
      'MessageType': messageType,
      'Content': content.trim(),
      'MediaUrl': mediaUrl.trim(),
      if (fileName.trim().isNotEmpty) 'FileName': fileName.trim(),
      if (fileSize.trim().isNotEmpty) 'FileSize': fileSize.trim(),
    });
  }

  Future<bool> sendPoll({
    required String question,
    required List<String> options,
    required bool multipleAnswers,
  }) {
    if (question.trim().isEmpty) {
      _showMessage('Poll question is required.');
      return Future.value(false);
    }
    if (options.where((option) => option.trim().isNotEmpty).length < 2) {
      _showMessage('Add at least two poll options.');
      return Future.value(false);
    }
    return sendMessage({
      'MessageType': 'poll',
      'PollQuestion': question.trim(),
      'PollOptions': options
          .map((option) => option.trim())
          .where((option) => option.isNotEmpty)
          .toList(),
      'PollMultipleAnswers': multipleAnswers,
    });
  }

  Future<bool> sendContact({
    required String name,
    required String username,
    required String phone,
    required String contactId,
  }) {
    if (name.trim().isEmpty) {
      _showMessage('Contact name is required.');
      return Future.value(false);
    }
    return sendMessage({
      'MessageType': 'contact',
      'ContactName': name.trim(),
      'ContactUsername': username.trim(),
      'ContactPhone': phone.trim(),
      'ContactId': contactId.trim(),
    });
  }

  Future<bool> sendEvent({
    required String title,
    required String date,
    required String time,
  }) {
    if (title.trim().isEmpty) {
      _showMessage('Event title is required.');
      return Future.value(false);
    }
    return sendMessage({
      'MessageType': 'event',
      'EventTitle': title.trim(),
      'EventDate': date.trim(),
      'EventTime': time.trim(),
    });
  }

  Future<bool> editMessage(String messageId, String content) async {
    final trimmed = content.trim();
    if (messageId.isEmpty || trimmed.isEmpty) return false;
    if (isActionBusy.value) return false;
    isActionBusy.value = true;
    try {
      await _editMessage.call(conversationId.value, messageId, trimmed);
      final index = messages.indexWhere((message) => message.id == messageId);
      if (index >= 0) {
        messages[index] = messages[index].copyWith(
          content: trimmed,
          isEdited: true,
        );
        unawaited(_persistMessages());
      }
      _showMessage('Message updated.');
      return true;
    } on Object catch (error) {
      _showMessage(_message(error));
      return false;
    } finally {
      isActionBusy.value = false;
    }
  }

  Future<void> voteOnPoll(String messageId, int optionIndex) async {
    if (isActionBusy.value) return;
    isActionBusy.value = true;
    try {
      await _votePoll.call(messageId, optionIndex);
      await _refreshPoll(messageId);
      _showMessage('Vote recorded.');
    } on Object catch (error) {
      _showMessage(_message(error));
    } finally {
      isActionBusy.value = false;
    }
  }

  Future<void> _refreshPoll(String messageId) async {
    try {
      final response = await _getPollDetails.call(messageId);
      final nested = ChatJson.object(response, const ['poll', 'Poll']);
      final data = ChatJson.object(response, const [
        'data',
        'Data',
        'result',
        'Result',
      ]);
      final source = nested.isNotEmpty
          ? nested
          : (data.isNotEmpty ? data : response);
      final poll = PollInfo.tryParse(source);
      if (poll == null) return;
      final index = messages.indexWhere((message) => message.id == messageId);
      if (index >= 0) {
        messages[index] = messages[index].copyWith(poll: poll);
        unawaited(_persistMessages());
      }
    } on Object {
      // The vote itself succeeded; refreshed counts are best-effort.
    }
  }

  Future<void> setArchived(bool archived) async {
    if (isActionBusy.value) return;
    isActionBusy.value = true;
    try {
      await _archiveConversation.call(
        conversationId.value,
        isArchived: archived,
      );
      _showMessage(archived ? 'Chat archived.' : 'Chat unarchived.');
      if (Get.isRegistered<ChatsController>()) {
        unawaited(Get.find<ChatsController>().loadConversations(silent: true));
      }
    } on Object catch (error) {
      _showMessage(_message(error));
    } finally {
      isActionBusy.value = false;
    }
  }

  Future<void> lock(String password) async {
    if (password.isEmpty) {
      _showMessage('Enter a password.');
      return;
    }
    if (isActionBusy.value) return;
    isActionBusy.value = true;
    try {
      await _conversationLock.lock(conversationId.value, password);
      _showMessage('Chat locked.');
    } on Object catch (error) {
      _showMessage(_message(error));
    } finally {
      isActionBusy.value = false;
    }
  }

  Future<void> unlock(String password) async {
    if (password.isEmpty) {
      _showMessage('Enter the chat password.');
      return;
    }
    if (isActionBusy.value) return;
    isActionBusy.value = true;
    try {
      await _conversationLock.unlock(conversationId.value, password);
      _showMessage('Chat unlocked.');
    } on Object catch (error) {
      _showMessage(_message(error));
    } finally {
      isActionBusy.value = false;
    }
  }

  Future<void> leaveGroup() async {
    if (isActionBusy.value) return;
    isActionBusy.value = true;
    try {
      await _leaveGroup.call(conversationId.value);
      _showMessage('You left the group.');
      if (Get.isRegistered<ChatsController>()) {
        unawaited(Get.find<ChatsController>().loadConversations(silent: true));
      }
      Get.offAllNamed(AppRoutes.home);
    } on Object catch (error) {
      _showMessage(_message(error));
    } finally {
      isActionBusy.value = false;
    }
  }

  void _showMessage(String message) {
    Get.snackbar(
      'Saanbit',
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  String _message(Object error) => error is AuthApiException
      ? error.message
      : 'Something went wrong. Please try again.';

  @override
  void onClose() {
    composer.dispose();
    super.onClose();
  }
}
