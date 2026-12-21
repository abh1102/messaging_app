import 'dart:async';

import 'package:get/get.dart';

import '../../../../core/storage/local_cache.dart';
import '../../../auth/data/api_http_client.dart';
import '../../data/services/get_chat_media_service.dart';
import '../../domain/models/chat_models.dart';

class ChatMediaController extends GetxController {
  ChatMediaController({GetChatMediaService? getMedia})
    : _getMedia = getMedia ?? Get.find<GetChatMediaService>();

  final GetChatMediaService _getMedia;

  static const types = ['media', 'files', 'links'];
  static const senders = ['all', 'me'];
  static const sortOptions = ['newest', 'oldest'];

  final type = 'media'.obs;
  final sentBy = 'all'.obs;
  final sortBy = 'newest'.obs;
  final conversationId = ''.obs;
  final items = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      conversationId.value = (args['conversationId'] ?? '').toString();
    }
    unawaited(_restoreThenLoad());
  }

  String get _cacheKey =>
      'chat.media.${conversationId.value}.${type.value}.'
      '${sentBy.value}.${sortBy.value}';

  Future<void> _restoreThenLoad() async {
    final cached = await LocalCache.readList(_cacheKey);
    if (cached != null && cached.isNotEmpty && items.isEmpty) {
      items.assignAll(cached.whereType<Map>().map(Map<String, dynamic>.from));
    }
    await load();
  }

  Future<void> load({bool silent = false}) async {
    if (isLoading.value) return;
    if (!silent) isLoading.value = true;
    errorMessage.value = '';
    try {
      final response = await _getMedia.call(
        type: type.value,
        sentBy: sentBy.value,
        sortBy: sortBy.value,
        conversationId: conversationId.value.isEmpty
            ? null
            : conversationId.value,
      );
      items.assignAll(
        ChatJson.list(response, const [
          'media',
          'Media',
          'items',
          'Items',
          'results',
          'Results',
          'messages',
          'Messages',
          'files',
          'Files',
          'links',
          'Links',
        ]),
      );
      unawaited(LocalCache.write(_cacheKey, items.toList()));
    } on Object catch (error) {
      errorMessage.value = error is AuthApiException
          ? error.message
          : 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  void setType(String value) {
    if (type.value == value) return;
    type.value = value;
    load();
  }

  void setSender(String value) {
    if (sentBy.value == value) return;
    sentBy.value = value;
    load();
  }

  void setSort(String value) {
    if (sortBy.value == value) return;
    sortBy.value = value;
    load();
  }

  String titleOf(Map<String, dynamic> item) => ChatJson.text(item, const [
    'title',
    'Title',
    'fileName',
    'FileName',
    'name',
    'Name',
  ]);
}
