import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';

class HomeController extends GetxController {
  final selectedTabIndex = 0.obs;
  final selectedChatFilter = 'All'.obs;
  final searchQuery = ''.obs;

  static const tabs = ['Chats', 'Calls', 'Updates', 'Settings'];
  static const chatFilters = [
    'All',
    'Unread',
    'Groups',
    'Personal',
    'Archived',
  ];

  void selectTab(int index) {
    selectedTabIndex.value = index;
  }

  void selectChatFilter(String filter) {
    selectedChatFilter.value = filter;
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  void selectDrawerItem(String item) {
    switch (item) {
      case 'Chats':
        selectTab(0);
        break;
      case 'Calls':
        selectTab(1);
        break;
      case 'Status':
        selectTab(2);
        break;
      case 'Settings':
        selectTab(3);
        break;
      case 'Message Requests':
        Get.toNamed(AppRoutes.messageRequests);
        break;
      case 'Archived':
        selectTab(0);
        selectChatFilter('Archived');
        break;
      case 'Starred':
        Get.toNamed(AppRoutes.starredMessages);
        break;
      case 'Media':
        Get.toNamed(AppRoutes.chatMedia);
        break;
      default:
        Get.toNamed(AppRoutes.section(item));
    }
  }
}
