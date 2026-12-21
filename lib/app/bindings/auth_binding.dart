import 'package:get/get.dart';

import '../../core/storage/session_store.dart';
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
import '../../features/auth/data/session_service.dart';
import '../../features/auth/data/services/forgot_password_service.dart';
import '../../features/auth/data/services/login_service.dart';
import '../../features/auth/data/services/reset_password_service.dart';
import '../../features/auth/data/services/signup_service.dart';
import '../../features/auth/data/services/username_availability_service.dart';
import '../../features/auth/data/services/verify_otp_service.dart';
import '../../features/auth/presentation/controllers/login_controller.dart';
import '../../features/auth/presentation/controllers/signup_controller.dart';
import '../../features/chat/data/services/accept_message_request_service.dart';
import '../../features/chat/data/services/add_group_members_service.dart';
import '../../features/chat/data/services/archive_conversation_service.dart';
import '../../features/chat/data/services/conversation_lock_service.dart';
import '../../features/chat/data/services/create_group_service.dart';
import '../../features/chat/data/services/create_private_chat_service.dart';
import '../../features/chat/data/services/decline_message_request_service.dart';
import '../../features/chat/data/services/dismiss_group_admin_service.dart';
import '../../features/chat/data/services/edit_message_service.dart';
import '../../features/chat/data/services/get_chat_media_service.dart';
import '../../features/chat/data/services/get_conversations_service.dart';
import '../../features/chat/data/services/get_declined_message_requests_service.dart';
import '../../features/chat/data/services/get_message_requests_service.dart';
import '../../features/chat/data/services/get_messages_service.dart';
import '../../features/chat/data/services/get_poll_details_service.dart';
import '../../features/chat/data/services/get_starred_messages_service.dart';
import '../../features/chat/data/services/leave_group_service.dart';
import '../../features/chat/data/services/make_group_admin_service.dart';
import '../../features/chat/data/services/mark_conversation_read_service.dart';
import '../../features/chat/data/services/mark_messages_opened_service.dart';
import '../../features/chat/data/services/remove_group_member_service.dart';
import '../../features/chat/data/services/send_message_service.dart';
import '../../features/chat/data/services/update_group_service.dart';
import '../../features/chat/data/services/vote_poll_service.dart';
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
  AuthBinding({this.apiClient, this.sessionStore});

  final ApiHttpClient? apiClient;
  final SessionStore? sessionStore;

  @override
  void dependencies() {
    // Keep the API client and session alive across route changes: GetX's
    // route-scoped smart management deletes lazily-registered singletons when
    // a route is disposed (e.g. login -> home), which would drop the token.
    final api = apiClient ?? ApiHttpClient();
    final store = sessionStore ?? SharedPreferencesSessionStore();
    Get.put<ApiHttpClient>(api, permanent: true);
    Get.put<SessionStore>(store, permanent: true);
    Get.put<SessionService>(
      SessionService(store: store, api: api),
      permanent: true,
    );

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
    Get.lazyPut<GetConversationsService>(
      () => GetConversationsService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<CreatePrivateChatService>(
      () => CreatePrivateChatService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<GetMessagesService>(
      () => GetMessagesService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<SendMessageService>(
      () => SendMessageService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<EditMessageService>(
      () => EditMessageService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<MarkConversationReadService>(
      () => MarkConversationReadService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<MarkMessagesOpenedService>(
      () => MarkMessagesOpenedService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<GetStarredMessagesService>(
      () => GetStarredMessagesService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<GetChatMediaService>(
      () => GetChatMediaService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<ArchiveConversationService>(
      () => ArchiveConversationService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<ConversationLockService>(
      () => ConversationLockService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<VotePollService>(
      () => VotePollService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<GetPollDetailsService>(
      () => GetPollDetailsService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<GetMessageRequestsService>(
      () => GetMessageRequestsService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<GetDeclinedMessageRequestsService>(
      () => GetDeclinedMessageRequestsService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<AcceptMessageRequestService>(
      () => AcceptMessageRequestService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<DeclineMessageRequestService>(
      () => DeclineMessageRequestService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<CreateGroupService>(
      () => CreateGroupService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<UpdateGroupService>(
      () => UpdateGroupService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<AddGroupMembersService>(
      () => AddGroupMembersService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<RemoveGroupMemberService>(
      () => RemoveGroupMemberService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<MakeGroupAdminService>(
      () => MakeGroupAdminService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<DismissGroupAdminService>(
      () => DismissGroupAdminService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<LeaveGroupService>(
      () => LeaveGroupService(Get.find()),
      fenix: true,
    );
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
