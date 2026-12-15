import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/validators/auth_form_validator.dart';
import '../controllers/signup_controller.dart';
import '../widgets/auth_page_shell.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_text_field.dart';

class SignupPage extends GetView<SignupController> {
  const SignupPage({super.key});

  static final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return AuthPageShell(
      isSignup: true,
      child: AuthGlassCard(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Create Your Account',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Join us and start chatting with your friends, family and the world.',
                style: TextStyle(color: AppColors.muted, fontSize: 14),
              ),
              const SizedBox(height: 21),
              AuthTextField(
                controller: controller.fullNameController,
                hintText: 'Full Name',
                prefixIcon: Icons.person_outline,
                validator: (value) =>
                    AuthFormValidator.requiredText(value, 'Full name'),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
              ),
              const SizedBox(height: 12),
              AuthTextField(
                controller: controller.usernameController,
                hintText: 'Username (optional)',
                prefixIcon: Icons.alternate_email,
                textInputAction: TextInputAction.next,
                suffixIcon: Obx(
                  () => TextButton(
                    onPressed: controller.isCheckingUsername.value
                        ? null
                        : controller.checkUsernameAvailability,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.gold,
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: Text(
                      controller.isCheckingUsername.value
                          ? 'Checking'
                          : 'Find / Buy',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              AuthTextField(
                controller: controller.emailController,
                hintText: 'Email Address',
                prefixIcon: Icons.mail_outline,
                validator: AuthFormValidator.email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
              ),
              const SizedBox(height: 12),
              AuthTextField(
                controller: controller.phoneController,
                hintText: 'Phone Number',
                prefixIcon: Icons.phone_outlined,
                validator: AuthFormValidator.phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.telephoneNumber],
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final genderField = _genderField();
                  final dobField = _dateOfBirthField(context);
                  if (constraints.maxWidth < 420) {
                    return Column(
                      children: [
                        genderField,
                        const SizedBox(height: 12),
                        dobField,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: genderField),
                      const SizedBox(width: 12),
                      Expanded(child: dobField),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              Obx(
                () => AuthTextField(
                  controller: controller.signupPasswordController,
                  hintText: 'Password',
                  prefixIcon: Icons.lock_outline,
                  validator: (value) =>
                      AuthFormValidator.requiredText(value, 'Password'),
                  obscureText: !controller.signupPasswordVisible.value,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  suffixIcon: IconButton(
                    tooltip: controller.signupPasswordVisible.value
                        ? 'Hide password'
                        : 'Show password',
                    onPressed: controller.toggleSignupPasswordVisibility,
                    icon: Icon(
                      controller.signupPasswordVisible.value
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Obx(
                () => AuthTextField(
                  controller: controller.confirmPasswordController,
                  hintText: 'Confirm Password',
                  prefixIcon: Icons.lock_outline,
                  validator: (value) => AuthFormValidator.confirmPassword(
                    value,
                    controller.signupPasswordController.text,
                  ),
                  obscureText: !controller.confirmPasswordVisible.value,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  suffixIcon: IconButton(
                    tooltip: controller.confirmPasswordVisible.value
                        ? 'Hide password'
                        : 'Show password',
                    onPressed: controller.toggleConfirmPasswordVisibility,
                    icon: Icon(
                      controller.confirmPasswordVisible.value
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 17),
              Obx(
                () => AuthPrimaryButton(
                  label: 'Create Account',
                  isLoading: controller.isSubmitting.value,
                  onPressed: () {
                    if (_formKey.currentState?.validate() ?? false) {
                      controller.signup();
                    }
                  },
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Already have an account?',
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                    TextButton(
                      onPressed: () => Get.offNamed(AppRoutes.login),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.gold,
                        padding: const EdgeInsets.symmetric(horizontal: 7),
                      ),
                      child: const Text(
                        'Login',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _genderField() {
    return Obx(
      () => DropdownButtonFormField<String>(
        initialValue: controller.selectedGender.value,
        isExpanded: true,
        dropdownColor: const Color(0xFF18283B),
        style: const TextStyle(color: Colors.white),
        decoration: authInputDecoration(
          hintText: 'Gender',
          prefixIcon: Icons.person_outline,
        ),
        icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.muted),
        items: const [
          DropdownMenuItem(value: 'Male', child: Text('Male')),
          DropdownMenuItem(value: 'Female', child: Text('Female')),
          DropdownMenuItem(value: 'Other', child: Text('Other')),
        ],
        onChanged: (value) {
          if (value != null) controller.selectGender(value);
        },
        validator: (value) => value == null ? 'Select your gender' : null,
      ),
    );
  }

  Widget _dateOfBirthField(BuildContext context) {
    return FormField<DateTime>(
      initialValue: controller.dateOfBirth.value,
      validator: (value) => value == null ? 'Select your date of birth' : null,
      builder: (field) {
        return InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: () async {
            final now = DateTime.now();
            final selected = controller.dateOfBirth.value;
            final date = await showDatePicker(
              context: context,
              initialDate:
                  selected ?? DateTime(now.year - 18, now.month, now.day),
              firstDate: DateTime(1900),
              lastDate: now,
              helpText: 'Select date of birth',
              builder: (context, child) => Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.dark(
                    primary: AppColors.gold,
                    onPrimary: AppColors.ink,
                    surface: Color(0xFF18283B),
                    onSurface: Colors.white,
                  ),
                ),
                child: child!,
              ),
            );
            if (date != null) {
              controller.selectDateOfBirth(date);
              field.didChange(date);
            }
          },
          child: InputDecorator(
            decoration: authInputDecoration(
              hintText: 'DOB (DD/MM/YYYY)',
              prefixIcon: Icons.calendar_month_outlined,
            ).copyWith(errorText: field.errorText),
            child: Obx(() {
              final date = controller.dateOfBirth.value;
              if (date == null) {
                return const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'DOB (DD/MM/YYYY)',
                    style: TextStyle(color: AppColors.muted),
                  ),
                );
              }
              final formatted =
                  '${date.day.toString().padLeft(2, '0')}/'
                  '${date.month.toString().padLeft(2, '0')}/${date.year}';
              return Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  formatted,
                  style: const TextStyle(color: Colors.white),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
