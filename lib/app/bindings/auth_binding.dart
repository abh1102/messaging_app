import 'package:get/get.dart';

import '../../features/account/data/services/block_user_service.dart';
import '../../features/account/data/services/get_privacy_settings_service.dart';
import '../../features/account/data/services/get_usage_stats_service.dart';
import '../../features/account/data/services/get_user_profile_service.dart';
import '../../features/account/data/services/logout_service.dart';
import '../../features/account/data/services/search_users_service.dart';
import '../../features/account/data/services/unblock_user_service.dart';
import '../../features/account/data/services/update_privacy_settings_service.dart';
import '../../features/account/data/services/update_user_profile_service.dart';
import '../../features/auth/data/api_http_client.dart';
import '../../features/auth/data/services/forgot_password_service.dart';
import '../../features/auth/data/services/login_service.dart';
import '../../features/auth/data/services/reset_password_service.dart';
import '../../features/auth/data/services/signup_service.dart';
import '../../features/auth/data/services/username_availability_service.dart';
import '../../features/auth/data/services/verify_otp_service.dart';
import '../../features/auth/presentation/controllers/login_controller.dart';
import '../../features/auth/presentation/controllers/signup_controller.dart';
import '../../features/designer/data/services/designer_forgot_password_service.dart';
import '../../features/designer/data/services/designer_login_service.dart';
import '../../features/designer/data/services/designer_logout_service.dart';
import '../../features/designer/data/services/designer_reset_password_service.dart';
import '../../features/designer/data/services/designer_signup_service.dart';
import '../../features/designer/data/services/designer_verify_otp_service.dart';
import '../../features/designer/data/services/get_designer_profile_service.dart';
import '../../features/designer/data/services/update_designer_profile_service.dart';
import '../../features/designer/presentation/controllers/designer_controller.dart';

class AuthBinding extends Bindings {
  AuthBinding({this.apiClient});

  final ApiHttpClient? apiClient;

  @override
  void dependencies() {
    if (apiClient == null) {
      Get.lazyPut<ApiHttpClient>(() => ApiHttpClient(), fenix: true);
    } else {
      Get.put<ApiHttpClient>(apiClient!, permanent: true);
    }

    Get.lazyPut<LoginService>(() => LoginService(Get.find()), fenix: true);
    Get.lazyPut<SignupService>(() => SignupService(Get.find()), fenix: true);
    Get.lazyPut<UsernameAvailabilityService>(
      () => UsernameAvailabilityService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<ForgotPasswordService>(
      () => ForgotPasswordService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<VerifyOtpService>(
      () => VerifyOtpService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<ResetPasswordService>(
      () => ResetPasswordService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<GetUserProfileService>(
      () => GetUserProfileService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<UpdateUserProfileService>(
      () => UpdateUserProfileService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<SearchUsersService>(
      () => SearchUsersService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<GetPrivacySettingsService>(
      () => GetPrivacySettingsService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<UpdatePrivacySettingsService>(
      () => UpdatePrivacySettingsService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<BlockUserService>(
      () => BlockUserService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<UnblockUserService>(
      () => UnblockUserService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<GetUsageStatsService>(
      () => GetUsageStatsService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<LogoutService>(() => LogoutService(Get.find()), fenix: true);
    Get.lazyPut<DesignerSignupService>(
      () => DesignerSignupService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<DesignerLoginService>(
      () => DesignerLoginService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<DesignerForgotPasswordService>(
      () => DesignerForgotPasswordService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<DesignerVerifyOtpService>(
      () => DesignerVerifyOtpService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<DesignerResetPasswordService>(
      () => DesignerResetPasswordService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<GetDesignerProfileService>(
      () => GetDesignerProfileService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<UpdateDesignerProfileService>(
      () => UpdateDesignerProfileService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<DesignerLogoutService>(
      () => DesignerLogoutService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<LoginController>(() => LoginController(), fenix: true);
    Get.lazyPut<SignupController>(() => SignupController(), fenix: true);
    Get.lazyPut<DesignerController>(() => DesignerController(), fenix: true);
  }
}
