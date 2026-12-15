import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/validators/auth_form_validator.dart';
import '../controllers/login_controller.dart';
import '../widgets/auth_page_shell.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_text_field.dart';

class LoginPage extends GetView<LoginController> {
  const LoginPage({super.key});

  static final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return AuthPageShell(
      isSignup: false,
      child: AuthGlassCard(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome Back',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Log in to your account',
                style: TextStyle(color: AppColors.muted, fontSize: 15),
              ),
              const SizedBox(height: 23),
              AuthTextField(
                controller: controller.loginPhoneController,
                hintText: 'Phone Number',
                prefixIcon: Icons.phone_outlined,
                validator: AuthFormValidator.phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.telephoneNumber],
              ),
              const SizedBox(height: 14),
              Obx(
                () => AuthTextField(
                  controller: controller.loginPasswordController,
                  hintText: 'Password',
                  prefixIcon: Icons.lock_outline,
                  validator: (value) =>
                      AuthFormValidator.requiredText(value, 'Password'),
                  obscureText: !controller.loginPasswordVisible.value,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  suffixIcon: IconButton(
                    tooltip: controller.loginPasswordVisible.value
                        ? 'Hide password'
                        : 'Show password',
                    onPressed: controller.toggleLoginPasswordVisibility,
                    icon: Icon(
                      controller.loginPasswordVisible.value
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 9),
              Obx(
                () => Row(
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: controller.rememberMe.value,
                        onChanged: (value) {
                          if (value != null) {
                            controller.toggleRememberMe(value);
                          }
                        },
                        activeColor: AppColors.gold,
                        checkColor: AppColors.ink,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    const Text(
                      'Remember me',
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: controller.startPasswordRecovery,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.gold,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                      child: const Text('Forgot password?'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Obx(
                () => AuthPrimaryButton(
                  label: 'Login',
                  isLoading: controller.isSubmitting.value,
                  onPressed: () {
                    if (_formKey.currentState?.validate() ?? false) {
                      controller.login();
                    }
                  },
                ),
              ),
              const SizedBox(height: 19),
              Divider(color: Colors.white.withValues(alpha: 0.22)),
              const SizedBox(height: 9),
              Center(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      "Don't have an account?",
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                    TextButton(
                      onPressed: () => Get.toNamed(AppRoutes.signup),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.gold,
                        padding: const EdgeInsets.symmetric(horizontal: 7),
                      ),
                      child: const Text(
                        'Sign Up',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
              Center(
                child: TextButton.icon(
                  onPressed: () => Get.toNamed(AppRoutes.designer),
                  icon: const Icon(Icons.design_services_outlined, size: 18),
                  label: const Text('Designer portal'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.gold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
