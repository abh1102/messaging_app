import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../auth/data/api_http_client.dart';
import '../../data/services/create_group_service.dart';
import '../../domain/models/chat_models.dart';
import 'chats_controller.dart';

class CreateGroupController extends GetxController {
  CreateGroupController({CreateGroupService? createGroup})
    : _createGroup = createGroup ?? Get.find<CreateGroupService>();

  final CreateGroupService _createGroup;

  final nameController = TextEditingController();
  final iconController = TextEditingController();
  final participantsController = TextEditingController();
  final isSubmitting = false.obs;

  final permissions = <String, bool>{
    'EditGroupSettings': true,
    'SendNewMessages': true,
    'AddOtherMembers': true,
    'SendMessageHistory': true,
    'ReadOldMessages': true,
    'InviteViaLink': true,
    'ApproveNewMembers': false,
  }.obs;

  static const permissionLabels = <String, String>{
    'EditGroupSettings': 'Edit group settings',
    'SendNewMessages': 'Send new messages',
    'AddOtherMembers': 'Add other members',
    'SendMessageHistory': 'Send message history',
    'ReadOldMessages': 'Read old messages',
    'InviteViaLink': 'Invite via link',
    'ApproveNewMembers': 'Approve new members',
  };

  void togglePermission(String key, bool value) {
    permissions[key] = value;
  }

  List<String> get participantUsernames => participantsController.text
      .split(RegExp(r'[,\n]'))
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty)
      .toList();

  Future<void> submit() async {
    if (isSubmitting.value) return;
    final name = nameController.text.trim();
    if (name.isEmpty) {
      _showMessage('Enter a group name.');
      return;
    }
    final participants = participantUsernames;
    if (participants.isEmpty) {
      _showMessage('Add at least one participant username.');
      return;
    }
    isSubmitting.value = true;
    try {
      final response = await _createGroup.call({
        'GroupName': name,
        'ParticipantPhones': participants,
        'GroupIcon': iconController.text.trim(),
        'GroupPermissions': {...permissions},
      });
      final nested = ChatJson.object(response, const [
        'group',
        'Group',
        'conversation',
        'Conversation',
      ]);
      final source = nested.isNotEmpty ? nested : response;
      var id = ChatJson.directText(source, const [
        '_id',
        'id',
        'conversationId',
        'ConversationId',
      ]);
      if (id.isEmpty) {
        id = ChatJson.text(response, const [
          '_id',
          'id',
          'conversationId',
          'ConversationId',
        ]);
      }
      if (Get.isRegistered<ChatsController>()) {
        unawaited(Get.find<ChatsController>().loadConversations(silent: true));
      }
      _showMessage('Group created.');
      if (id.isNotEmpty) {
        Get.offNamed(
          AppRoutes.chatDetail,
          arguments: {'conversationId': id, 'title': name, 'isGroup': true},
        );
      } else {
        Get.back(result: true);
      }
    } on Object catch (error) {
      _showMessage(
        error is AuthApiException
            ? error.message
            : 'Something went wrong. Please try again.',
      );
    } finally {
      isSubmitting.value = false;
    }
  }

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
    iconController.dispose();
    participantsController.dispose();
    super.onClose();
  }
}
