import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../auth/data/api_http_client.dart';
import '../../data/services/accept_message_request_service.dart';
import '../../data/services/decline_message_request_service.dart';
import '../../data/services/get_declined_message_requests_service.dart';
import '../../data/services/get_message_requests_service.dart';
import '../../domain/models/chat_models.dart';

class MessageRequestsController extends GetxController {
  MessageRequestsController({
    GetMessageRequestsService? getRequests,
    GetDeclinedMessageRequestsService? getDeclined,
    AcceptMessageRequestService? acceptRequest,
    DeclineMessageRequestService? declineRequest,
  }) : _getRequests = getRequests ?? Get.find<GetMessageRequestsService>(),
       _getDeclined =
           getDeclined ?? Get.find<GetDeclinedMessageRequestsService>(),
       _acceptRequest =
           acceptRequest ?? Get.find<AcceptMessageRequestService>(),
       _declineRequest =
           declineRequest ?? Get.find<DeclineMessageRequestService>();

  final GetMessageRequestsService _getRequests;
  final GetDeclinedMessageRequestsService _getDeclined;
  final AcceptMessageRequestService _acceptRequest;
  final DeclineMessageRequestService _declineRequest;

  final received = <MessageRequest>[].obs;
  final declined = <MessageRequest>[].obs;
  final isLoadingReceived = false.obs;
  final isLoadingDeclined = false.obs;
  final receivedError = ''.obs;
  final declinedError = ''.obs;
  final busyId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadReceived();
    loadDeclined();
  }

  Future<void> loadReceived({bool silent = false}) async {
    if (isLoadingReceived.value) return;
    if (!silent) isLoadingReceived.value = true;
    receivedError.value = '';
    try {
      final response = await _getRequests.call();
      received.assignAll(MessageRequest.listFrom(response));
    } on Object catch (error) {
      receivedError.value = _message(error);
    } finally {
      isLoadingReceived.value = false;
    }
  }

  Future<void> loadDeclined({bool silent = false}) async {
    if (isLoadingDeclined.value) return;
    if (!silent) isLoadingDeclined.value = true;
    declinedError.value = '';
    try {
      final response = await _getDeclined.call();
      declined.assignAll(MessageRequest.listFrom(response));
    } on Object catch (error) {
      declinedError.value = _message(error);
    } finally {
      isLoadingDeclined.value = false;
    }
  }

  Future<void> accept(MessageRequest request) async {
    if (request.id.isEmpty || busyId.value.isNotEmpty) return;
    busyId.value = request.id;
    try {
      await _acceptRequest.call(request.id);
      received.removeWhere((item) => item.id == request.id);
      _showMessage('Message request accepted.');
      unawaited(loadReceived(silent: true));
    } on Object catch (error) {
      _showMessage(_message(error));
    } finally {
      busyId.value = '';
    }
  }

  Future<void> decline(MessageRequest request) async {
    if (request.id.isEmpty || busyId.value.isNotEmpty) return;
    busyId.value = request.id;
    try {
      await _declineRequest.call(request.id);
      received.removeWhere((item) => item.id == request.id);
      _showMessage('Message request declined.');
      unawaited(loadReceived(silent: true));
      unawaited(loadDeclined(silent: true));
    } on Object catch (error) {
      _showMessage(_message(error));
    } finally {
      busyId.value = '';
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

  String _message(Object error) => error is AuthApiException
      ? error.message
      : 'Something went wrong. Please try again.';
}
