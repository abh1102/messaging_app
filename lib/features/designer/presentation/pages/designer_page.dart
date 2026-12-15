import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/validators/auth_form_validator.dart';
import '../../../auth/presentation/widgets/auth_page_shell.dart';
import '../../../auth/presentation/widgets/auth_primary_button.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../controllers/designer_controller.dart';

class DesignerPage extends GetView<DesignerController> {
  const DesignerPage({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final tab = controller.selectedTab.value;
    return AuthPageShell(
      isSignup: tab == 1,
      backgroundAsset: 'assets/images/auth_scenic_bg.png',
      topAction: OutlinedButton.icon(
        onPressed: Get.back,
        icon: const Icon(Icons.arrow_back, size: 18),
        label: const Text('User Portal'),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: const Color(0xB9101A29),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        ),
      ),
      child: AuthGlassCard(
        child: switch (tab) {
          1 => _signupCard(context),
          2 => _profileCard(),
          _ => _loginCard(),
        },
      ),
    );
  });

  Widget _loginCard() => Form(
    key: controller.loginFormKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Designer Login',
          style: TextStyle(
            color: Colors.white,
            fontSize: 27,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Access your designer studio and themes',
          style: TextStyle(color: AppColors.muted, fontSize: 15),
        ),
        const SizedBox(height: 23),
        AuthTextField(
          controller: controller.emailController,
          hintText: 'designer@example.com',
          prefixIcon: Icons.mail_outline,
          validator: AuthFormValidator.email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
        ),
        const SizedBox(height: 14),
        Obx(
          () => AuthTextField(
            controller: controller.passwordController,
            hintText: 'Password',
            prefixIcon: Icons.lock_outline,
            validator: (value) =>
                AuthFormValidator.requiredText(value, 'Password'),
            obscureText: !controller.passwordVisible.value,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            suffixIcon: IconButton(
              tooltip: controller.passwordVisible.value
                  ? 'Hide password'
                  : 'Show password',
              onPressed: controller.togglePasswordVisibility,
              icon: Icon(
                controller.passwordVisible.value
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
                    if (value != null) controller.toggleRememberMe(value);
                  },
                  activeColor: AppColors.gold,
                  checkColor: AppColors.ink,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.6)),
                ),
              ),
              const SizedBox(width: 7),
              const Text(
                'Remember me',
                style: TextStyle(color: AppColors.muted, fontSize: 13),
              ),
              const Spacer(),
              TextButton(
                onPressed: controller.recoverPassword,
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
            isLoading: controller.isBusy.value,
            onPressed: () {
              if (controller.loginFormKey.currentState?.validate() ?? false) {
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
                "Don't have a designer account?",
                style: TextStyle(color: AppColors.muted, fontSize: 13),
              ),
              TextButton(
                onPressed: () => controller.selectedTab.value = 1,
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
      ],
    ),
  );

  Widget _signupCard(BuildContext context) => Form(
    key: controller.signupFormKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Become a Designer',
          style: TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Create your designer studio account and craft themes',
          style: TextStyle(color: AppColors.muted, fontSize: 14),
        ),
        const SizedBox(height: 21),
        AuthTextField(
          controller: controller.nameController,
          hintText: 'Full Name',
          prefixIcon: Icons.person_outline,
          validator: (value) => AuthFormValidator.requiredText(value, 'Name'),
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
        ),
        const SizedBox(height: 12),
        AuthTextField(
          controller: controller.emailController,
          hintText: 'designer@example.com',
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
            final gender = _genderField();
            final dob = _dobField(context);
            if (constraints.maxWidth < 420) {
              return Column(
                children: [gender, const SizedBox(height: 12), dob],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: gender),
                const SizedBox(width: 12),
                Expanded(child: dob),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Obx(
          () => AuthTextField(
            controller: controller.passwordController,
            hintText: 'Password (min 6 characters)',
            prefixIcon: Icons.lock_outline,
            validator: (value) => (value?.length ?? 0) < 6
                ? 'Password must be at least 6 characters'
                : null,
            obscureText: !controller.passwordVisible.value,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            suffixIcon: IconButton(
              tooltip: controller.passwordVisible.value
                  ? 'Hide password'
                  : 'Show password',
              onPressed: controller.togglePasswordVisibility,
              icon: Icon(
                controller.passwordVisible.value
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
              controller.passwordController.text,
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
            label: 'Create Designer Account',
            isLoading: controller.isBusy.value,
            onPressed: () {
              if (controller.signupFormKey.currentState?.validate() ?? false) {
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
                onPressed: () => controller.selectedTab.value = 0,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.gold,
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                ),
                child: const Text(
                  'Sign In',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _profileCard() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Designer Profile',
        style: TextStyle(
          color: Colors.white,
          fontSize: 26,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 18),
      AuthTextField(
        controller: controller.nameController,
        hintText: 'Name',
        prefixIcon: Icons.person_outline,
      ),
      const SizedBox(height: 12),
      Text(
        controller.emailController.text,
        style: const TextStyle(color: AppColors.muted),
      ),
      const SizedBox(height: 12),
      AuthTextField(
        controller: controller.phoneController,
        hintText: 'Phone',
        prefixIcon: Icons.phone_outlined,
        keyboardType: TextInputType.phone,
      ),
      const SizedBox(height: 12),
      AuthTextField(
        controller: controller.bioController,
        hintText: 'Bio',
        prefixIcon: Icons.notes_outlined,
      ),
      const SizedBox(height: 12),
      AuthTextField(
        controller: controller.genderController,
        hintText: 'Gender',
        prefixIcon: Icons.person_outline,
      ),
      const SizedBox(height: 12),
      AuthTextField(
        controller: controller.dobController,
        hintText: 'DOB (DD/MM/YYYY)',
        prefixIcon: Icons.calendar_month_outlined,
      ),
      const SizedBox(height: 12),
      AuthTextField(
        controller: controller.profilePicController,
        hintText: 'Profile picture data URI',
        prefixIcon: Icons.image_outlined,
      ),
      const SizedBox(height: 17),
      Obx(
        () => AuthPrimaryButton(
          label: 'Update Profile',
          isLoading: controller.isBusy.value,
          onPressed: controller.saveProfile,
        ),
      ),
      Center(
        child: TextButton.icon(
          onPressed: controller.logout,
          icon: const Icon(Icons.logout_outlined, size: 18),
          label: const Text('Sign out'),
          style: TextButton.styleFrom(foregroundColor: AppColors.gold),
        ),
      ),
    ],
  );

  Widget _genderField() {
    final gender = controller.genderController.text.toLowerCase();
    final selected = const ['male', 'female', 'other'].contains(gender)
        ? gender
        : 'female';
    return DropdownButtonFormField<String>(
      initialValue: selected,
      isExpanded: true,
      dropdownColor: const Color(0xFF18283B),
      style: const TextStyle(color: Colors.white),
      decoration: authInputDecoration(
        hintText: 'Gender',
        prefixIcon: Icons.person_outline,
      ),
      icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.muted),
      items: const [
        DropdownMenuItem(value: 'male', child: Text('Male')),
        DropdownMenuItem(value: 'female', child: Text('Female')),
        DropdownMenuItem(value: 'other', child: Text('Other')),
      ],
      onChanged: (value) {
        if (value != null) controller.genderController.text = value;
      },
    );
  }

  Widget _dobField(BuildContext context) => FormField<DateTime>(
    validator: (value) => value == null ? 'Select your date of birth' : null,
    builder: (field) => InkWell(
      borderRadius: BorderRadius.circular(17),
      onTap: () async {
        final now = DateTime.now();
        final date = await showDatePicker(
          context: context,
          initialDate: DateTime(now.year - 18, now.month, now.day),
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
          controller.dobController.text =
              '${date.day.toString().padLeft(2, '0')}/'
              '${date.month.toString().padLeft(2, '0')}/${date.year}';
          field.didChange(date);
        }
      },
      child: InputDecorator(
        decoration: authInputDecoration(
          hintText: 'DOB (DD/MM/YYYY)',
          prefixIcon: Icons.calendar_month_outlined,
        ).copyWith(errorText: field.errorText),
        child: Text(
          controller.dobController.text.isEmpty
              ? 'DOB (DD/MM/YYYY)'
              : controller.dobController.text,
          style: TextStyle(
            color: controller.dobController.text.isEmpty
                ? AppColors.muted
                : Colors.white,
          ),
        ),
      ),
    ),
  );
}
