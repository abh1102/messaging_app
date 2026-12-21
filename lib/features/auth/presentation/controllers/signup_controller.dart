import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../data/api_http_client.dart';
import '../../data/services/signup_service.dart';
import '../../data/services/username_availability_service.dart';
import '../../data/session_service.dart';

class SignupController extends GetxController {
  SignupController({
    SignupService? signupService,
    UsernameAvailabilityService? usernameAvailabilityService,
  }) : _signupService = signupService ?? Get.find<SignupService>(),
       _usernameAvailabilityService =
           usernameAvailabilityService ??
           Get.find<UsernameAvailabilityService>();

  final SignupService _signupService;
  final UsernameAvailabilityService _usernameAvailabilityService;
  final fullNameController = TextEditingController();
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final signupPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final signupPasswordVisible = false.obs;
  final confirmPasswordVisible = false.obs;
  final isSubmitting = false.obs;
  final isCheckingUsername = false.obs;
  final selectedGender = 'Male'.obs;
  final dateOfBirth = Rxn<DateTime>();

  void toggleSignupPasswordVisibility() => signupPasswordVisible.toggle();

  void toggleConfirmPasswordVisibility() => confirmPasswordVisible.toggle();

  void selectGender(String value) => selectedGender.value = value;

  void selectDateOfBirth(DateTime value) => dateOfBirth.value = value;

  Future<void> signup() async {
    final dob = dateOfBirth.value;
    if (dob == null) return;
    await _submit(() async {
      await _signupService.signup(
        name: fullNameController.text.trim(),
        username: usernameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        password: signupPasswordController.text,
        gender: selectedGender.value,
        dob:
            '${dob.day.toString().padLeft(2, '0')}/'
            '${dob.month.toString().padLeft(2, '0')}/${dob.year}',
      );
      if (Get.isRegistered<SessionService>()) {
        await Get.find<SessionService>().flush();
      }
      Get.offAllNamed(AppRoutes.home, arguments: const {'demoMode': false});
    });
  }

  Future<void> checkUsernameAvailability() async {
    final username = usernameController.text.trim();
    if (username.isEmpty) {
      _showMessage('Enter a username first.');
      return;
    }
    isCheckingUsername.value = true;
    try {
      final result = await _usernameAvailabilityService.check(username);
      final available = _readAvailability(result);
      _showMessage(
        available == null
            ? _readMessage(result) ?? 'Username checked.'
            : available
            ? 'Username is available.'
            : 'Username is already taken.',
      );
    } on Object catch (error) {
      _showMessage(_errorMessage(error));
    } finally {
      isCheckingUsername.value = false;
    }
  }

  Future<void> _submit(Future<void> Function() action) async {
    if (isSubmitting.value) return;
    isSubmitting.value = true;
    try {
      await action();
    } on Object catch (error) {
      _showMessage(_errorMessage(error));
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

  String _errorMessage(Object error) => error is AuthApiException
      ? error.message
      : 'Something went wrong. Please try again.';

  String? _readMessage(Map<String, dynamic> response) =>
      ApiHttpClient.findString(response, const ['message', 'Message']);

  bool? _readAvailability(Map<String, dynamic> response) {
    for (final key in const ['available', 'isAvailable', 'Available']) {
      final value = response[key];
      if (value is bool) return value;
    }
    return null;
  }

  @override
  void onClose() {
    fullNameController.dispose();
    usernameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    signupPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
