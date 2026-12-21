import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../auth/data/api_http_client.dart';
import '../../../auth/data/session_service.dart';
import '../../data/services/designer_forgot_password_service.dart';
import '../../data/services/designer_login_service.dart';
import '../../data/services/designer_logout_service.dart';
import '../../data/services/designer_reset_password_service.dart';
import '../../data/services/designer_signup_service.dart';
import '../../data/services/designer_verify_otp_service.dart';
import '../../data/services/get_designer_profile_service.dart';
import '../../data/services/update_designer_profile_service.dart';

class DesignerController extends GetxController {
  DesignerController({
    DesignerLoginService? loginService,
    DesignerSignupService? signupService,
    DesignerForgotPasswordService? forgotPasswordService,
    DesignerVerifyOtpService? verifyOtpService,
    DesignerResetPasswordService? resetPasswordService,
    GetDesignerProfileService? getProfileService,
    UpdateDesignerProfileService? updateProfileService,
    DesignerLogoutService? logoutService,
  }) : _loginService = loginService ?? Get.find<DesignerLoginService>(),
       _signupService = signupService ?? Get.find<DesignerSignupService>(),
       _forgotPasswordService =
           forgotPasswordService ?? Get.find<DesignerForgotPasswordService>(),
       _verifyOtpService =
           verifyOtpService ?? Get.find<DesignerVerifyOtpService>(),
       _resetPasswordService =
           resetPasswordService ?? Get.find<DesignerResetPasswordService>(),
       _getProfileService =
           getProfileService ?? Get.find<GetDesignerProfileService>(),
       _updateProfileService =
           updateProfileService ?? Get.find<UpdateDesignerProfileService>(),
       _logoutService = logoutService ?? Get.find<DesignerLogoutService>();

  final DesignerLoginService _loginService;
  final DesignerSignupService _signupService;
  final DesignerForgotPasswordService _forgotPasswordService;
  final DesignerVerifyOtpService _verifyOtpService;
  final DesignerResetPasswordService _resetPasswordService;
  final GetDesignerProfileService _getProfileService;
  final UpdateDesignerProfileService _updateProfileService;
  final DesignerLogoutService _logoutService;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final phoneController = TextEditingController();
  final bioController = TextEditingController();
  final genderController = TextEditingController(text: 'female');
  final dobController = TextEditingController();
  final profilePicController = TextEditingController();
  final selectedTab = 0.obs;
  final isBusy = false.obs;
  final rememberMe = true.obs;
  final passwordVisible = false.obs;
  final confirmPasswordVisible = false.obs;
  final loginFormKey = GlobalKey<FormState>();
  final signupFormKey = GlobalKey<FormState>();

  void toggleRememberMe(bool value) => rememberMe.value = value;

  void togglePasswordVisibility() => passwordVisible.toggle();

  void toggleConfirmPasswordVisibility() => confirmPasswordVisible.toggle();

  Future<void> login() => _run(() async {
    await _loginService.call(
      email: emailController.text.trim(),
      password: passwordController.text,
    );
    await _flushSession();
    selectedTab.value = 2;
    await _loadProfile();
  });

  Future<void> signup() => _run(() async {
    await _signupService.call(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text,
      phone: phoneController.text.trim(),
      bio: bioController.text.trim(),
      gender: genderController.text.trim(),
      dob: dobController.text.trim(),
      profilePic: profilePicController.text.trim(),
    );
    await _flushSession();
    selectedTab.value = 2;
    await _loadProfile();
  });

  Future<void> _flushSession() async {
    if (Get.isRegistered<SessionService>()) {
      await Get.find<SessionService>().flush();
    }
  }

  Future<void> recoverPassword() async {
    final email = await _prompt('Password recovery', 'Email address');
    if (email == null || email.trim().isEmpty) return;
    final phone = await _prompt('Password recovery', 'Phone number');
    if (phone == null || phone.trim().isEmpty) return;
    await _run(() async {
      await _forgotPasswordService.call(
        email: email.trim(),
        phone: phone.trim(),
      );
      final otp = await _prompt('Verify code', 'OTP');
      if (otp == null || otp.trim().isEmpty) return;
      final result = await _verifyOtpService.call(
        email: email.trim(),
        otp: otp.trim(),
      );
      final token = ApiHttpClient.findString(result, const [
        'ResetToken',
        'resetToken',
        'token',
      ]);
      if (token == null) {
        throw const AuthApiException('The API did not return a reset token.');
      }
      final newPassword = await _prompt('Reset password', 'New password');
      if (newPassword == null || newPassword.isEmpty) return;
      await _resetPasswordService.call(
        resetToken: token,
        newPassword: newPassword,
      );
      _showMessage('Password updated.');
    });
  }

  Future<void> loadProfile() => _run(_loadProfile);

  Future<void> _loadProfile() async {
    final response = await _getProfileService.call();
    nameController.text = _value(response, const ['Name', 'name']);
    emailController.text = _value(response, const ['Email', 'email']);
    phoneController.text = _value(response, const ['Phone', 'phone']);
    bioController.text = _value(response, const ['Bio', 'bio']);
    genderController.text = _value(response, const ['Gender', 'gender']);
    dobController.text = _value(response, const ['DOB', 'dob']);
    profilePicController.text = _value(response, const [
      'ProfilePic',
      'profilePic',
    ]);
  }

  Future<void> saveProfile() => _run(() async {
    await _updateProfileService.call(
      name: nameController.text.trim(),
      phone: phoneController.text.trim(),
      bio: bioController.text.trim(),
      gender: genderController.text.trim(),
      dob: dobController.text.trim(),
      profilePic: profilePicController.text.trim(),
    );
    _showMessage('Designer profile updated.');
  });

  Future<void> logout() async {
    if (isBusy.value) return;
    isBusy.value = true;
    try {
      await _logoutService.call();
    } on Object catch (error) {
      _showMessage(
        error is AuthApiException
            ? error.message
            : 'Something went wrong. Please try again.',
      );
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
      _showMessage(
        error is AuthApiException
            ? error.message
            : 'Something went wrong. Please try again.',
      );
    } finally {
      isBusy.value = false;
    }
  }

  Future<String?> _prompt(String title, String label) async {
    final input = TextEditingController();
    final value = await Get.dialog<String>(
      AlertDialog(
        title: Text(title),
        content: TextField(
          controller: input,
          autofocus: true,
          decoration: InputDecoration(labelText: label),
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Get.back(result: input.text),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    input.dispose();
    return value;
  }

  String _value(dynamic value, List<String> keys) {
    if (value is Map) {
      for (final key in keys) {
        if (value[key] != null) return value[key].toString();
      }
      for (final nested in value.values) {
        final found = _value(nested, keys);
        if (found.isNotEmpty) return found;
      }
    }
    return '';
  }

  void _showMessage(String message) => Get.snackbar(
    'Saanbit Designer',
    message,
    snackPosition: SnackPosition.BOTTOM,
    margin: const EdgeInsets.all(16),
  );

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneController.dispose();
    bioController.dispose();
    genderController.dispose();
    dobController.dispose();
    profilePicController.dispose();
    super.onClose();
  }
}
