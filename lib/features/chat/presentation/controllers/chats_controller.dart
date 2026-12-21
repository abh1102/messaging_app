import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/storage/local_cache.dart';
import '../../../auth/data/api_http_client.dart';
import '../../data/services/archive_conversation_service.dart';
import '../../data/services/conversation_lock_service.dart';
import '../../data/services/get_conversations_service.dart';
import '../../data/services/mark_conversation_read_service.dart';
import '../../domain/models/chat_models.dart';

class ChatsController extends GetxController {
  ChatsController({
    GetConversationsService? getConversations,
    ArchiveConversationService? archiveConversation,
    MarkConversationReadService? markConversationRead,
    ConversationLockService? conversationLock,
  }) : _getConversations =
           getConversations ?? Get.find<GetConversationsService>(),
       _archiveConversation =
           archiveConversation ?? Get.find<ArchiveConversationService>(),
       _markConversationRead =
           markConversationRead ?? Get.find<MarkConversationReadService>(),
       _conversationLock =
           conversationLock ?? Get.find<ConversationLockService>();

  final GetConversationsService _getConversations;
  final ArchiveConversationService _archiveConversation;
  final MarkConversationReadService _markConversationRead;
  final ConversationLockService _conversationLock;

  final conversations = <ChatConversation>[].obs;
  final isLoading = false.obs;
  final isRefreshing = false.obs;
  final isActionBusy = false.obs;
  final errorMessage = ''.obs;

  static const _cacheKey = 'chat.conversations';

  @override
  void onInit() {
    super.onInit();
    unawaited(_restoreThenLoad());
  }

  Future<void> _restoreThenLoad() async {
    await _restoreCache();
    await loadConversations();
  }

  Future<void> _restoreCache() async {
    final cached = await LocalCache.readList(_cacheKey);
    if (cached == null || cached.isEmpty || conversations.isNotEmpty) return;
    conversations.assignAll(ChatConversation.listFrom({'items': cached}));
  }

  Future<void> _persistCache() => LocalCache.write(
    _cacheKey,
    conversations.map((conversation) {
      return {
        ...conversation.raw,
        '_id': conversation.id,
        'isArchived': conversation.isArchived,
        'isLocked': conversation.isLocked,
        'unreadCount': conversation.unreadCount,
      };
    }).toList(),
  );

  Future<void> loadConversations({bool silent = false}) async {
    if (isRefreshing.value || isLoading.value) return;
    if (silent) {
      isRefreshing.value = true;
    } else {
      isLoading.value = true;
    }
    errorMessage.value = '';
    try {
      final response = await _getConversations.call();
      conversations.assignAll(ChatConversation.listFrom(response));
      unawaited(_persistCache());
    } on Object catch (error) {
      errorMessage.value = _message(error);
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  List<ChatConversation> filteredConversations({
    required String query,
    required String filter,
  }) {
    final normalized = query.trim().toLowerCase();
    return conversations.where((conversation) {
      final matchesFilter = switch (filter) {
        'Unread' => !conversation.isArchived && conversation.unreadCount > 0,
        'Groups' => !conversation.isArchived && conversation.isGroup,
        'Personal' => !conversation.isArchived && !conversation.isGroup,
        'Archived' => conversation.isArchived,
        _ => !conversation.isArchived,
      };
      if (!matchesFilter) return false;
      if (normalized.isEmpty) return true;
      return conversation.title.toLowerCase().contains(normalized) ||
          conversation.subtitle.toLowerCase().contains(normalized);
    }).toList()..sort((a, b) {
      final first = a.lastActivityAt;
      final second = b.lastActivityAt;
      if (first == null && second == null) return 0;
      if (first == null) return 1;
      if (second == null) return -1;
      return second.compareTo(first);
    });
  }

  Future<void> markRead(ChatConversation conversation) => _run(() async {
    await _markConversationRead.call(conversation.id);
    _replace(conversation.raw, conversation.id, (current) {
      return ChatConversation(
        id: current.id,
        title: current.title,
        subtitle: current.subtitle,
        isGroup: current.isGroup,
        isArchived: current.isArchived,
        isLocked: current.isLocked,
        unreadCount: 0,
        lastActivityAt: current.lastActivityAt,
        avatar: current.avatar,
        raw: current.raw,
      );
    });
    unawaited(_persistCache());
    _showMessage('Marked as read.');
  });

  Future<void> setArchived(ChatConversation conversation, bool archived) =>
      _run(() async {
        await _archiveConversation.call(conversation.id, isArchived: archived);
        _showMessage(archived ? 'Chat archived.' : 'Chat unarchived.');
        await loadConversations(silent: true);
      });

  Future<void> lock(ChatConversation conversation, String password) =>
      _run(() async {
        await _conversationLock.lock(conversation.id, password);
        _showMessage('Chat locked.');
        await loadConversations(silent: true);
      });

  Future<void> unlock(ChatConversation conversation, String password) =>
      _run(() async {
        await _conversationLock.unlock(conversation.id, password);
        _showMessage('Chat unlocked.');
        await loadConversations(silent: true);
      });

  void _replace(
    Map<String, dynamic> raw,
    String id,
    ChatConversation Function(ChatConversation) update,
  ) {
    final index = conversations.indexWhere(
      (item) => item.id == id || identical(item.raw, raw),
    );
    if (index < 0) return;
    conversations[index] = update(conversations[index]);
  }

  Future<void> _run(Future<void> Function() action) async {
    if (isActionBusy.value) return;
    isActionBusy.value = true;
    try {
      await action();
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
}
