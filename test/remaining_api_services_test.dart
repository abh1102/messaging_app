import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:messaging_app/features/auth/data/api_http_client.dart';
import 'package:messaging_app/features/account/data/services/block_user_service.dart';
import 'package:messaging_app/features/account/data/services/get_privacy_settings_service.dart';
import 'package:messaging_app/features/account/data/services/get_usage_stats_service.dart';
import 'package:messaging_app/features/account/data/services/get_user_profile_service.dart';
import 'package:messaging_app/features/account/data/services/logout_service.dart';
import 'package:messaging_app/features/account/data/services/search_users_service.dart';
import 'package:messaging_app/features/account/data/services/unblock_user_service.dart';
import 'package:messaging_app/features/account/data/services/update_privacy_settings_service.dart';
import 'package:messaging_app/features/account/data/services/update_user_profile_service.dart';
import 'package:messaging_app/features/designer/data/services/designer_forgot_password_service.dart';
import 'package:messaging_app/features/designer/data/services/designer_login_service.dart';
import 'package:messaging_app/features/designer/data/services/designer_logout_service.dart';
import 'package:messaging_app/features/designer/data/services/designer_reset_password_service.dart';
import 'package:messaging_app/features/designer/data/services/designer_signup_service.dart';
import 'package:messaging_app/features/designer/data/services/designer_verify_otp_service.dart';
import 'package:messaging_app/features/designer/data/services/get_designer_profile_service.dart';
import 'package:messaging_app/features/designer/data/services/update_designer_profile_service.dart';

void main() {
  test(
    'remaining user and designer services call collection endpoints',
    () async {
      final requests = <http.Request>[];
      final api = ApiHttpClient(
        client: MockClient((request) async {
          requests.add(request);
          return http.Response('{}', 200);
        }),
      )..setAuthToken('test-session');

      await GetUserProfileService(api).call();
      await UpdateUserProfileService(api).call({'Name': 'Rajnish'});
      await SearchUsersService(api).call('raj');
      await GetPrivacySettingsService(api).call();
      await UpdatePrivacySettingsService(api).call({'BlockedUsers': []});
      await BlockUserService(api).call('user-1');
      await UnblockUserService(api).call('user-1');
      await GetUsageStatsService(api).call();
      await LogoutService(api).call();

      await DesignerSignupService(api).call(
        name: 'Jane Designer',
        email: 'jane@example.com',
        password: 'secret',
        phone: '9876543210',
        bio: 'Product designer',
        gender: 'female',
        dob: '20/05/1997',
      );
      await DesignerLoginService(
        api,
      ).call(email: 'jane@example.com', password: 'secret');
      await DesignerForgotPasswordService(
        api,
      ).call(email: 'jane@example.com', phone: '9876543210');
      await DesignerVerifyOtpService(
        api,
      ).call(email: 'jane@example.com', otp: '123456');
      await DesignerResetPasswordService(
        api,
      ).call(resetToken: 'reset-token', newPassword: 'new-secret');
      api.setAuthToken('designer-session');
      await GetDesignerProfileService(api).call();
      await UpdateDesignerProfileService(api).call(
        name: 'Jane Designer',
        phone: '9876543210',
        bio: 'Updated bio',
        gender: 'female',
        dob: '20/05/1997',
      );
      await DesignerLogoutService(api).call();

      expect(
        requests.map((request) => '${request.method} ${request.url.path}'),
        [
          'GET /v1/api/users/profile',
          'PUT /v1/api/users/profile',
          'GET /v1/api/users/search',
          'GET /v1/api/users/privacy',
          'PUT /v1/api/users/privacy',
          'POST /v1/api/users/block/user-1',
          'POST /v1/api/users/unblock/user-1',
          'GET /v1/api/users/usage-stats',
          'POST /v1/api/users/logout',
          'POST /v1/api/designers/signup',
          'POST /v1/api/designers/login',
          'POST /v1/api/designers/forgot-password',
          'POST /v1/api/designers/verify-otp',
          'POST /v1/api/designers/reset-password',
          'GET /v1/api/designers/profile',
          'PUT /v1/api/designers/profile',
          'POST /v1/api/designers/logout',
        ],
      );
      expect(requests.first.headers['authorization'], 'Bearer test-session');
      expect(requests[14].headers['authorization'], 'Bearer designer-session');
    },
  );
}
