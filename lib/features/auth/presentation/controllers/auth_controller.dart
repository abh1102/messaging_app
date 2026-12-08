import '../../../../app/routes/app_routes.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthController extends GetxController {
  final loginPhoneController = TextEditingController();
  final loginPasswordController = TextEditingController();
  final fullNameController = TextEditingController();
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final signupPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final rememberMe = true.obs;
  final loginPasswordVisible = false.obs;
  final signupPasswordVisible = false.obs;
  final confirmPasswordVisible = false.obs;
  final selectedGender = 'Male'.obs;
  final dateOfBirth = Rxn<DateTime>();

  void toggleRememberMe(bool value) => rememberMe.value = value;

  void toggleLoginPasswordVisibility() {
    loginPasswordVisible.toggle();
  }

  void toggleSignupPasswordVisibility() {
    signupPasswordVisible.toggle();
  }

  void toggleConfirmPasswordVisibility() {
    confirmPasswordVisible.toggle();
  }

  void selectGender(String value) => selectedGender.value = value;

  void selectDateOfBirth(DateTime value) => dateOfBirth.value = value;

  void continueToDemoHome() {
    Get.offAllNamed(AppRoutes.home, arguments: const {'demoMode': true});
  }

  void showFeatureComingLater(String feature) {
    Get.snackbar(
      '$feature coming later',
      'This feature will be added in a later phase.',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  @override
  void onClose() {
    loginPhoneController.dispose();
    loginPasswordController.dispose();
    fullNameController.dispose();
    usernameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    signupPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
