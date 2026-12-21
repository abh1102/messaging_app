import 'package:get/get.dart';

import '../../features/account/presentation/controllers/account_api_controller.dart';
import '../../features/account/presentation/pages/account_api_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/chat/presentation/controllers/chat_detail_controller.dart';
import '../../features/chat/presentation/controllers/chat_media_controller.dart';
import '../../features/chat/presentation/controllers/chats_controller.dart';
import '../../features/chat/presentation/controllers/create_group_controller.dart';
import '../../features/chat/presentation/controllers/group_settings_controller.dart';
import '../../features/chat/presentation/controllers/message_requests_controller.dart';
import '../../features/chat/presentation/controllers/starred_messages_controller.dart';
import '../../features/chat/presentation/pages/chat_detail_page.dart';
import '../../features/chat/presentation/pages/chat_media_page.dart';
import '../../features/chat/presentation/pages/create_group_page.dart';
import '../../features/chat/presentation/pages/group_settings_page.dart';
import '../../features/chat/presentation/pages/message_requests_page.dart';
import '../../features/chat/presentation/pages/starred_messages_page.dart';
import '../../features/designer/presentation/pages/designer_page.dart';
import '../../features/home/presentation/controllers/home_controller.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/home/presentation/pages/home_section_page.dart';
import '../../features/settings/presentation/controllers/settings_controller.dart';
import '../../features/settings/presentation/pages/settings_detail_page.dart';
import 'app_routes.dart';

abstract final class AppPages {
  static final pages = <GetPage<void>>[
    GetPage<void>(name: AppRoutes.login, page: () => const LoginPage()),
    GetPage<void>(name: AppRoutes.signup, page: () => const SignupPage()),
    GetPage<void>(name: AppRoutes.designer, page: () => const DesignerPage()),
    GetPage<void>(
      name: AppRoutes.home,
      page: () => const HomePage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<HomeController>(() => HomeController(), fenix: true);
        Get.lazyPut<ChatsController>(() => ChatsController(), fenix: true);
        Get.lazyPut<SettingsController>(
          () => SettingsController(),
          fenix: true,
        );
        Get.lazyPut<AccountApiController>(
          () => AccountApiController(),
          fenix: true,
        );
      }),
    ),
    GetPage<void>(
      name: AppRoutes.chatDetail,
      page: () => const ChatDetailPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ChatDetailController>(
          () => ChatDetailController(),
          fenix: true,
        );
      }),
    ),
    GetPage<void>(
      name: AppRoutes.messageRequests,
      page: () => const MessageRequestsPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<MessageRequestsController>(
          () => MessageRequestsController(),
          fenix: true,
        );
      }),
    ),
    GetPage<void>(
      name: AppRoutes.createGroup,
      page: () => const CreateGroupPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<CreateGroupController>(
          () => CreateGroupController(),
          fenix: true,
        );
      }),
    ),
    GetPage<void>(
      name: AppRoutes.groupSettings,
      page: () => const GroupSettingsPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<GroupSettingsController>(
          () => GroupSettingsController(),
          fenix: true,
        );
      }),
    ),
    GetPage<void>(
      name: AppRoutes.chatMedia,
      page: () => const ChatMediaPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ChatMediaController>(
          () => ChatMediaController(),
          fenix: true,
        );
      }),
    ),
    GetPage<void>(
      name: AppRoutes.starredMessages,
      page: () => const StarredMessagesPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<StarredMessagesController>(
          () => StarredMessagesController(),
          fenix: true,
        );
      }),
    ),
    GetPage<void>(
      name: AppRoutes.settingsSection,
      page: () {
        final section = Get.parameters['name'] ?? '';
        if (section == 'account' ||
            section == 'privacy' ||
            section == 'storage') {
          return AccountApiPage(
            initialTab: section == 'privacy'
                ? 1
                : section == 'storage'
                ? 3
                : 0,
          );
        }
        return SettingsDetailPage(sectionKey: section);
      },
    ),
    GetPage<void>(
      name: AppRoutes.homeSection,
      page: () => HomeSectionPage(section: Get.parameters['name'] ?? ''),
    ),
  ];
}
