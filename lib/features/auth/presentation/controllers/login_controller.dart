import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../data/api_http_client.dart';
import '../../data/services/forgot_password_service.dart';
import '../../data/services/login_service.dart';
import '../../data/services/reset_password_service.dart';
import '../../data/services/verify_otp_service.dart';
import '../../data/session_service.dart';

class LoginController extends GetxController {
  LoginController({
    LoginService? loginService,
    ForgotPasswordService? forgotPasswordService,
    VerifyOtpService? verifyOtpService,
    ResetPasswordService? resetPasswordService,
  }) : _loginService = loginService ?? Get.find<LoginService>(),
       _forgotPasswordService =
           forgotPasswordService ?? Get.find<ForgotPasswordService>(),
       _verifyOtpService = verifyOtpService ?? Get.find<VerifyOtpService>(),
       _resetPasswordService =
           resetPasswordService ?? Get.find<ResetPasswordService>();

  final LoginService _loginService;
  final ForgotPasswordService _forgotPasswordService;
  final VerifyOtpService _verifyOtpService;
  final ResetPasswordService _resetPasswordService;
  final loginPhoneController = TextEditingController();
  final loginPasswordController = TextEditingController();
  final rememberMe = true.obs;
  final loginPasswordVisible = false.obs;
  final isSubmitting = false.obs;

  void toggleRememberMe(bool value) => rememberMe.value = value;

  void toggleLoginPasswordVisibility() => loginPasswordVisible.toggle();

  Future<void> login() async {
    await _submit(() async {
      await _loginService.login(
        phone: loginPhoneController.text.trim(),
        password: loginPasswordController.text,
        rememberMe: rememberMe.value,
      );
      await _flushSession();
      Get.offAllNamed(AppRoutes.home, arguments: const {'demoMode': false});
    });
  }

  Future<void> startPasswordRecovery() async {
    final identifier = await _promptForValue(
      title: 'Reset password',
      label: 'Phone number or email',
    );
    if (identifier == null || identifier.trim().isEmpty) return;

    await _submit(() async {
      await _forgotPasswordService.sendCode(identifier);
      final otp = await _promptForValue(title: 'Verify code', label: 'OTP');
      if (otp == null || otp.trim().isEmpty) return;
      final verification = await _verifyOtpService.verify(
        identifier: identifier,
        otp: otp.trim(),
      );
      final resetToken = ApiHttpClient.findString(verification, const [
        'ResetToken',
        'resetToken',
        'token',
      ]);
      if (resetToken == null) {
        throw const AuthApiException(
          'OTP verified, but the server did not return a reset token.',
        );
      }
      final password = await _promptForValue(
        title: 'Choose a new password',
        label: 'New password',
        obscureText: true,
      );
      if (password == null || password.isEmpty) return;
      await _resetPasswordService.reset(
        resetToken: resetToken,
        newPassword: password,
      );
      _showMessage('Password updated. You can now log in.');
    });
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

  Future<String?> _promptForValue({
    required String title,
    required String label,
    bool obscureText = false,
  }) async {
    final textController = TextEditingController();
    final value = await Get.dialog<String>(
      AlertDialog(
        title: Text(title),
        content: TextField(
          controller: textController,
          autofocus: true,
          obscureText: obscureText,
          decoration: InputDecoration(labelText: label),
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Get.back(result: textController.text),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    textController.dispose();
    return value;
  }

  Future<void> _flushSession() async {
    if (Get.isRegistered<SessionService>()) {
      await Get.find<SessionService>().flush();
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

  @override
  void onClose() {
    loginPhoneController.dispose();
    loginPasswordController.dispose();
    super.onClose();
  }
}
