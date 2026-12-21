import 'package:get/get.dart';

import '../../../auth/data/api_http_client.dart';
import '../../data/services/get_starred_messages_service.dart';
import '../../domain/models/chat_models.dart';

class StarredMessagesController extends GetxController {
  StarredMessagesController({GetStarredMessagesService? getStarred})
    : _getStarred = getStarred ?? Get.find<GetStarredMessagesService>();

  final GetStarredMessagesService _getStarred;

  final messages = <ChatMessage>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load({bool silent = false}) async {
    if (isLoading.value) return;
    if (!silent) isLoading.value = true;
    errorMessage.value = '';
    try {
      final response = await _getStarred.call();
      messages.assignAll(ChatMessage.listFrom(response));
    } on Object catch (error) {
      errorMessage.value = error is AuthApiException
          ? error.message
          : 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }
}
