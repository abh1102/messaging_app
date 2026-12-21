import 'dart:async';

import 'package:get/get.dart';

import '../../../../core/storage/local_cache.dart';
import '../../../auth/data/api_http_client.dart';
import '../../data/services/get_starred_messages_service.dart';
import '../../domain/models/chat_models.dart';

class StarredMessagesController extends GetxController {
  StarredMessagesController({GetStarredMessagesService? getStarred})
    : _getStarred = getStarred ?? Get.find<GetStarredMessagesService>();

  final GetStarredMessagesService _getStarred;

  static const _cacheKey = 'chat.starred';

  final messages = <ChatMessage>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    unawaited(_restoreThenLoad());
  }

  Future<void> _restoreThenLoad() async {
    final cached = await LocalCache.readList(_cacheKey);
    if (cached != null && cached.isNotEmpty && messages.isEmpty) {
      messages.assignAll(ChatMessage.listFrom({'items': cached}));
    }
    await load();
  }

  Future<void> load({bool silent = false}) async {
    if (isLoading.value) return;
    if (!silent) isLoading.value = true;
    errorMessage.value = '';
    try {
      final response = await _getStarred.call();
      messages.assignAll(ChatMessage.listFrom(response));
      unawaited(
        LocalCache.write(
          _cacheKey,
          messages.map((message) => message.raw).toList(),
        ),
      );
    } on Object catch (error) {
      errorMessage.value = error is AuthApiException
          ? error.message
          : 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }
}
