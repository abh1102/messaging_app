import 'package:get/get.dart';

import '../../features/account/presentation/controllers/account_api_controller.dart';
import '../../features/account/presentation/pages/account_api_page.dart';
import '../../features/settings/presentation/controllers/settings_controller.dart';
import '../../features/settings/presentation/pages/settings_detail_page.dart';
import '../../features/home/presentation/controllers/home_controller.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/home/presentation/pages/home_section_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/designer/presentation/pages/designer_page.dart';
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
