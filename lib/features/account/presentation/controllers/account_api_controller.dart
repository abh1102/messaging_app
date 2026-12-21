import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/storage/local_cache.dart';
import '../../../auth/data/api_http_client.dart';
import '../../../auth/data/session_service.dart';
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

  @override
  void onInit() {
    super.onInit();
    unawaited(_restoreCache());
  }

  Future<void> _restoreCache() async {
    final profile = await LocalCache.readMap('account.profile');
    if (profile != null && profile.isNotEmpty) {
      _applyProfile(profile);
      profileLoaded.value = true;
    }
    final privacy = await LocalCache.readMap('account.privacy');
    if (privacy != null && privacy.isNotEmpty) {
      privacyJsonController.text = const JsonEncoder.withIndent(
        '  ',
      ).convert(_findNestedMap(privacy) ?? privacy);
    }
    final usage = await LocalCache.readMap('account.usage');
    if (usage != null && usage.isNotEmpty) {
      usageStats.value = const JsonEncoder.withIndent('  ').convert(usage);
    }
  }

  void _applyProfile(Map<String, dynamic> response) {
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
  }

  Future<void> loadProfile() async => _run(() async {
    final response = await _getProfile.call();
    _applyProfile(response);
    profileLoaded.value = true;
    await LocalCache.write('account.profile', response);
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
    final cached = await LocalCache.readMap('account.profile');
    final id = _stringValue(cached ?? const {}, const [
      '_id',
      'id',
      'userId',
      'UserId',
    ]);
    await LocalCache.write('account.profile', {
      if (id.isNotEmpty) '_id': id,
      'Name': nameController.text.trim(),
      'About': aboutController.text.trim(),
      'Email': emailController.text.trim(),
      'Username': usernameController.text.trim(),
      'Phone': phoneController.text.trim(),
      'Gender': genderController.text.trim(),
      'DOB': dobController.text.trim(),
      'AccountType': accountTypeController.text.trim(),
      'ProfilePic': profilePicController.text.trim(),
    });
    profileLoaded.value = true;
    _showMessage('Profile updated.');
  });

  Future<void> loadPrivacy() => _run(() async {
    final response = await _getPrivacy.call();
    privacyJsonController.text = const JsonEncoder.withIndent(
      '  ',
    ).convert(_findNestedMap(response) ?? response);
    await LocalCache.write('account.privacy', response);
  });

  Future<void> savePrivacy() => _run(() async {
    final decoded = jsonDecode(privacyJsonController.text);
    if (decoded is! Map<String, dynamic>) {
      throw const AuthApiException('Privacy settings must be a JSON object.');
    }
    await _updatePrivacy.call(decoded);
    await LocalCache.write('account.privacy', decoded);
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
    await LocalCache.write('account.usage', response);
  });

  Future<void> logout() async {
    if (isBusy.value) return;
    isBusy.value = true;
    try {
      await _logout.call();
    } on Object catch (error) {
      _showMessage(_errorMessage(error));
    } finally {
      if (Get.isRegistered<SessionService>()) {
        await Get.find<SessionService>().flush();
      }
      isBusy.value = false;
      Get.offAllNamed(AppRoutes.login);
    }
  }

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
