import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../auth/data/api_http_client.dart';
import '../../data/services/add_group_members_service.dart';
import '../../data/services/dismiss_group_admin_service.dart';
import '../../data/services/leave_group_service.dart';
import '../../data/services/make_group_admin_service.dart';
import '../../data/services/remove_group_member_service.dart';
import '../../data/services/update_group_service.dart';
import 'chats_controller.dart';

class GroupSettingsController extends GetxController {
  GroupSettingsController({
    UpdateGroupService? updateGroup,
    AddGroupMembersService? addMembers,
    RemoveGroupMemberService? removeMember,
    MakeGroupAdminService? makeAdmin,
    DismissGroupAdminService? dismissAdmin,
    LeaveGroupService? leaveGroup,
  }) : _updateGroup = updateGroup ?? Get.find<UpdateGroupService>(),
       _addMembers = addMembers ?? Get.find<AddGroupMembersService>(),
       _removeMember = removeMember ?? Get.find<RemoveGroupMemberService>(),
       _makeAdmin = makeAdmin ?? Get.find<MakeGroupAdminService>(),
       _dismissAdmin = dismissAdmin ?? Get.find<DismissGroupAdminService>(),
       _leaveGroup = leaveGroup ?? Get.find<LeaveGroupService>();

  final UpdateGroupService _updateGroup;
  final AddGroupMembersService _addMembers;
  final RemoveGroupMemberService _removeMember;
  final MakeGroupAdminService _makeAdmin;
  final DismissGroupAdminService _dismissAdmin;
  final LeaveGroupService _leaveGroup;

  final conversationId = ''.obs;
  final groupName = ''.obs;
  final isBusy = false.obs;

  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final timerController = TextEditingController();
  final iconController = TextEditingController();
  final addMembersController = TextEditingController();
  final memberIdController = TextEditingController();
  final allowReadOldMessages = true.obs;

  final permissions = <String, bool>{
    'EditGroupSettings': true,
    'SendNewMessages': true,
    'AddOtherMembers': true,
    'SendMessageHistory': true,
    'ReadOldMessages': true,
    'InviteViaLink': true,
    'ApproveNewMembers': false,
  }.obs;

  final Set<String> _touchedPermissions = <String>{};

  static const permissionLabels = <String, String>{
    'EditGroupSettings': 'Edit group settings',
    'SendNewMessages': 'Send new messages',
    'AddOtherMembers': 'Add other members',
    'SendMessageHistory': 'Send message history',
    'ReadOldMessages': 'Read old messages',
    'InviteViaLink': 'Invite via link',
    'ApproveNewMembers': 'Approve new members',
  };

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      conversationId.value = (args['conversationId'] ?? args['id'] ?? '')
          .toString();
      groupName.value = (args['title'] ?? args['groupName'] ?? '').toString();
      nameController.text = groupName.value;
    }
  }

  void togglePermission(String key, bool value) {
    permissions[key] = value;
    _touchedPermissions.add(key);
  }

  List<String> _splitNames(String value) => value
      .split(RegExp(r'[,\n]'))
      .map((entry) => entry.trim())
      .where((entry) => entry.isNotEmpty)
      .toList();

  Future<void> updateGroup() async {
    if (isBusy.value) return;
    final id = conversationId.value;
    if (id.isEmpty) {
      _showMessage('Conversation not found.');
      return;
    }
    final timerText = timerController.text.trim();
    int? disappearingTimer;
    if (timerText.isNotEmpty) {
      disappearingTimer = int.tryParse(timerText);
      if (disappearingTimer == null || disappearingTimer < 0) {
        _showMessage('Disappearing timer must be a number of seconds.');
        return;
      }
    }
    final body = <String, dynamic>{
      if (nameController.text.trim().isNotEmpty)
        'GroupName': nameController.text.trim(),
      if (descriptionController.text.trim().isNotEmpty)
        'Description': descriptionController.text.trim(),
      'DisappearingTimer': ?disappearingTimer,
      if (iconController.text.trim().isNotEmpty)
        'GroupIcon': iconController.text.trim(),
      if (_touchedPermissions.isNotEmpty)
        'GroupPermissions': {
          for (final entry in permissions.entries)
            if (_touchedPermissions.contains(entry.key)) entry.key: entry.value,
        },
    };
    if (body.isEmpty) {
      _showMessage('Change at least one field first.');
      return;
    }
    isBusy.value = true;
    try {
      await _updateGroup.call(id, body);
      _touchedPermissions.clear();
      _showMessage('Group updated.');
      if (Get.isRegistered<ChatsController>()) {
        unawaited(Get.find<ChatsController>().loadConversations(silent: true));
      }
    } on Object catch (error) {
      _showMessage(_message(error));
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> addMembers() async {
    if (isBusy.value) return;
    final id = conversationId.value;
    if (id.isEmpty) {
      _showMessage('Conversation not found.');
      return;
    }
    final participants = _splitNames(addMembersController.text);
    if (participants.isEmpty) {
      _showMessage('Enter at least one username.');
      return;
    }
    isBusy.value = true;
    try {
      await _addMembers.call(
        id,
        participantPhones: participants,
        allowReadOldMessages: allowReadOldMessages.value,
      );
      addMembersController.clear();
      _showMessage('Members added.');
    } on Object catch (error) {
      _showMessage(_message(error));
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> removeMember() => _memberAction(
    'Enter a member user ID first.',
    (id, userId) => _removeMember.call(id, userId),
    'Member removed.',
  );

  Future<void> makeAdmin() => _memberAction(
    'Enter a member user ID first.',
    (id, userId) => _makeAdmin.call(id, userId),
    'Member promoted to admin.',
  );

  Future<void> dismissAdmin() => _memberAction(
    'Enter a member user ID first.',
    (id, userId) => _dismissAdmin.call(id, userId),
    'Admin dismissed.',
  );

  Future<void> _memberAction(
    String emptyMessage,
    Future<Map<String, dynamic>> Function(String id, String userId) action,
    String successMessage,
  ) async {
    if (isBusy.value) return;
    final id = conversationId.value;
    final userId = memberIdController.text.trim();
    if (id.isEmpty || userId.isEmpty) {
      _showMessage(id.isEmpty ? 'Conversation not found.' : emptyMessage);
      return;
    }
    isBusy.value = true;
    try {
      await action(id, userId);
      _showMessage(successMessage);
    } on Object catch (error) {
      _showMessage(_message(error));
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> leaveGroup() async {
    if (isBusy.value) return;
    final id = conversationId.value;
    if (id.isEmpty) {
      _showMessage('Conversation not found.');
      return;
    }
    isBusy.value = true;
    try {
      await _leaveGroup.call(id);
      _showMessage('You left the group.');
      if (Get.isRegistered<ChatsController>()) {
        unawaited(Get.find<ChatsController>().loadConversations(silent: true));
      }
      Get.offAllNamed(AppRoutes.home);
    } on Object catch (error) {
      _showMessage(_message(error));
    } finally {
      isBusy.value = false;
    }
  }

  String _message(Object error) => error is AuthApiException
      ? error.message
      : 'Something went wrong. Please try again.';

  void _showMessage(String message) {
    Get.snackbar(
      'Saanbit',
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  @override
  void onClose() {
    nameController.dispose();
    descriptionController.dispose();
    timerController.dispose();
    iconController.dispose();
    addMembersController.dispose();
    memberIdController.dispose();
    super.onClose();
  }
}
