import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../auth/data/api_http_client.dart';
import '../../data/services/block_user_service.dart';
import '../../data/services/get_privacy_settings_service.dart';
import '../../data/services/get_usage_stats_service.dart';
import '../../data/services/get_user_profile_service.dart';
import '../../data/services/logout_service.dart';
import '../../data/services/search_users_service.dart';
import '../../data/services/unblock_user_service.dart';
import '../../data/services/update_privacy_settings_service.dart';
import '../../data/services/update_user_profile_service.dart';

class AccountApiController extends GetxController {
  AccountApiController({
    GetUserProfileService? getProfile,
    UpdateUserProfileService? updateProfile,
    SearchUsersService? searchUsers,
    GetPrivacySettingsService? getPrivacy,
    UpdatePrivacySettingsService? updatePrivacy,
    BlockUserService? blockUser,
    UnblockUserService? unblockUser,
    GetUsageStatsService? getUsageStats,
    LogoutService? logout,
  }) : _getProfile = getProfile ?? Get.find<GetUserProfileService>(),
       _updateProfile = updateProfile ?? Get.find<UpdateUserProfileService>(),
       _searchUsers = searchUsers ?? Get.find<SearchUsersService>(),
       _getPrivacy = getPrivacy ?? Get.find<GetPrivacySettingsService>(),
       _updatePrivacy =
           updatePrivacy ?? Get.find<UpdatePrivacySettingsService>(),
       _blockUser = blockUser ?? Get.find<BlockUserService>(),
       _unblockUser = unblockUser ?? Get.find<UnblockUserService>(),
       _getUsageStats = getUsageStats ?? Get.find<GetUsageStatsService>(),
       _logout = logout ?? Get.find<LogoutService>();

  final GetUserProfileService _getProfile;
  final UpdateUserProfileService _updateProfile;
  final SearchUsersService _searchUsers;
  final GetPrivacySettingsService _getPrivacy;
  final UpdatePrivacySettingsService _updatePrivacy;
  final BlockUserService _blockUser;
  final UnblockUserService _unblockUser;
  final GetUsageStatsService _getUsageStats;
  final LogoutService _logout;

  final nameController = TextEditingController();
  final aboutController = TextEditingController();
  final emailController = TextEditingController();
  final usernameController = TextEditingController();
  final phoneController = TextEditingController();
  final genderController = TextEditingController();
  final dobController = TextEditingController();
  final accountTypeController = TextEditingController(text: 'normal');
  final profilePicController = TextEditingController();
  final searchController = TextEditingController();
  final blockIdController = TextEditingController();
  final privacyJsonController = TextEditingController(
    text: _defaultPrivacyJson,
  );
  final isBusy = false.obs;
  final isSearching = false.obs;
  final profileLoaded = false.obs;
  final searchResults = <Map<String, dynamic>>[].obs;
  final usageStats = ''.obs;

  static const _defaultPrivacyJson = '''{
  "LastSeenPrivacy": "everyone",
  "LastSeenExcept": [],
  "OnlinePrivacy": "same_as_last_seen",
  "ProfilePicPrivacy": "everyone",
  "ProfilePicExcept": [],
  "AboutPrivacy": "everyone",
  "AboutExcept": [],
  "LinksPrivacy": "everyone",
  "LinksExcept": [],
  "GroupAddPrivacy": "everyone",
  "GroupAddExcept": [],
  "StatusPrivacy": "everyone",
  "StatusExcept": [],
  "StatusInclude": [],
  "BlockedUsers": [],
  "DefaultMessageTimer": 0,
  "GlobalStopMessages": false,
  "StorageSettings": {
    "AutoDownload": {"photos": true, "audio": true, "video": false, "documents": false},
    "UploadQuality": "standard",
    "AutoDownloadQuality": "standard",
    "ProxyAddress": ""
  },
  "NotificationSettings": {
    "MessageNotifications": {"Sound": true, "ShowNotifications": true, "ReactionNotifications": true},
    "GroupNotifications": {"Sound": true, "ShowNotifications": true, "ReactionNotifications": true},
    "StatusNotifications": {"ShowNotifications": true, "Sound": true, "ReactionNotifications": true},
    "General": {"ShowPreview": true, "CallNotifications": {"ShowNotifications": true, "PlayRingtone": true}}
  }
}''';

  Future<void> loadProfile() async => _run(() async {
    final response = await _getProfile.call();
    nameController.text = _stringValue(response, const ['Name', 'name']);
    aboutController.text = _stringValue(response, const ['About', 'about']);
    emailController.text = _stringValue(response, const ['Email', 'email']);
    usernameController.text = _stringValue(response, const [
      'Username',
      'username',
    ]);
    phoneController.text = _stringValue(response, const ['Phone', 'phone']);
    genderController.text = _stringValue(response, const ['Gender', 'gender']);
    dobController.text = _stringValue(response, const ['DOB', 'dob']);
    accountTypeController.text = _stringValue(response, const [
      'AccountType',
      'accountType',
    ]);
    profilePicController.text = _stringValue(response, const [
      'ProfilePic',
      'profilePic',
    ]);
    profileLoaded.value = true;
  });

  Future<void> saveProfile() => _run(() async {
    await _updateProfile.call({
      'Name': nameController.text.trim(),
      'About': aboutController.text.trim(),
      'Email': emailController.text.trim(),
      'Username': usernameController.text.trim(),
      'Phone': ApiHttpClient.phoneValue(phoneController.text),
      'Gender': genderController.text.trim().toLowerCase(),
      'DOB': dobController.text.trim(),
      'AccountType': accountTypeController.text.trim(),
      'ProfilePic': profilePicController.text.trim(),
    });
    _showMessage('Profile updated.');
  });

  Future<void> loadPrivacy() => _run(() async {
    final response = await _getPrivacy.call();
    privacyJsonController.text = const JsonEncoder.withIndent(
      '  ',
    ).convert(_findNestedMap(response) ?? response);
  });

  Future<void> savePrivacy() => _run(() async {
    final decoded = jsonDecode(privacyJsonController.text);
    if (decoded is! Map<String, dynamic>) {
      throw const AuthApiException('Privacy settings must be a JSON object.');
    }
    await _updatePrivacy.call(decoded);
    _showMessage('Privacy settings updated.');
  });

  Future<void> search() async {
    final query = searchController.text.trim();
    if (query.isEmpty) return;
    isSearching.value = true;
    try {
      final response = await _searchUsers.call(query);
      searchResults.assignAll(_findMaps(response));
    } on Object catch (error) {
      _showMessage(_errorMessage(error));
    } finally {
      isSearching.value = false;
    }
  }

  Future<void> block(String id) => _run(() async {
    await _blockUser.call(id);
    _showMessage('User blocked.');
  });

  Future<void> unblock(String id) => _run(() async {
    await _unblockUser.call(id);
    _showMessage('User unblocked.');
  });

  Future<void> blockEnteredId({required bool unblock}) async {
    final id = blockIdController.text.trim();
    if (id.isEmpty) {
      _showMessage('Enter a user ID first.');
      return;
    }
    if (unblock) {
      await this.unblock(id);
    } else {
      await block(id);
    }
  }

  Future<void> loadUsageStats() => _run(() async {
    final response = await _getUsageStats.call();
    usageStats.value = const JsonEncoder.withIndent('  ').convert(response);
  });

  Future<void> logout() => _run(() async {
    await _logout.call();
    Get.offAllNamed(AppRoutes.login);
  });

  Future<void> _run(Future<void> Function() action) async {
    if (isBusy.value) return;
    isBusy.value = true;
    try {
      await action();
    } on Object catch (error) {
      _showMessage(_errorMessage(error));
    } finally {
      isBusy.value = false;
    }
  }

  String _stringValue(dynamic value, List<String> keys) {
    if (value is Map) {
      for (final key in keys) {
        final field = value[key];
        if (field != null && field is! Map && field is! List) {
          return field.toString();
        }
      }
      for (final nested in value.values) {
        final found = _stringValue(nested, keys);
        if (found.isNotEmpty) return found;
      }
    }
    if (value is List) {
      for (final nested in value) {
        final found = _stringValue(nested, keys);
        if (found.isNotEmpty) return found;
      }
    }
    return '';
  }

  Map<String, dynamic>? _findNestedMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      if (value.keys.any((key) => key.toLowerCase().contains('privacy'))) {
        return value;
      }
      for (final nested in value.values) {
        final found = _findNestedMap(nested);
        if (found != null) return found;
      }
    }
    return null;
  }

  List<Map<String, dynamic>> _findMaps(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    if (value is Map) {
      for (final nested in value.values) {
        final found = _findMaps(nested);
        if (found.isNotEmpty) return found;
      }
    }
    return [];
  }

  String userId(Map<String, dynamic> user) =>
      _stringValue(user, const ['_id', 'id', 'UserId', 'userId']);

  String userName(Map<String, dynamic> user) =>
      _stringValue(user, const ['Name', 'name', 'Username', 'username']);

  String userSubtitle(Map<String, dynamic> user) =>
      _stringValue(user, const ['Username', 'username', 'Phone', 'phone']);

  void _showMessage(String message) {
    Get.snackbar(
      'Saanbit',
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  String _errorMessage(Object error) => error is AuthApiException
      ? error.message
      : 'Something went wrong. Please try again.';

  @override
  void onClose() {
    nameController.dispose();
    aboutController.dispose();
    emailController.dispose();
    usernameController.dispose();
    phoneController.dispose();
    genderController.dispose();
    dobController.dispose();
    accountTypeController.dispose();
    profilePicController.dispose();
    searchController.dispose();
    blockIdController.dispose();
    privacyJsonController.dispose();
    super.onClose();
  }
}
