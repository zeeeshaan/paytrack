import 'package:flutter/material.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/responsive/app_responsive.dart';
import '../../../../../../shared/app_widgets/textfield.dart';

class SignupFormFields extends StatefulWidget {
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;

  final String? nameError;
  final String? emailError;
  final String? phoneError;
  final String? passwordError;
  final String? confirmPasswordError;

  final Function(String) onNameChanged;
  final Function(String) onEmailChanged;
  final Function(String) onPhoneChanged;
  final Function(String) onPasswordChanged;
  final Function(String) onConfirmPasswordChanged;

  const SignupFormFields({
    super.key,
    required this.nameController,
    required this.emailController,
    required this.phoneController,
    required this.passwordController,
    required this.confirmPasswordController,
    this.nameError,
    this.emailError,
    this.phoneError,
    this.passwordError,
    this.confirmPasswordError,
    required this.onNameChanged,
    required this.onEmailChanged,
    required this.onPhoneChanged,
    required this.onPasswordChanged,
    required this.onConfirmPasswordChanged,
  });

  @override
  State<SignupFormFields> createState() => _SignupFormFieldsState();
}

class _SignupFormFieldsState extends State<SignupFormFields> {
  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Column(
      children: [
        // Name Field
        AppTextField(
          label: 'Full Name',
          hintText: 'Enter your full name',
          controller: widget.nameController,
          keyboardType: TextInputType.name,
          onChanged: widget.onNameChanged,
          errorText: widget.nameError,
          showErrorBorder: widget.nameError != null,
        ),
        SizedBox(height: sizes.paddingMedium),

        // Email Field
        AppTextField(
          label: AppStrings.emailLabel,
          hintText: AppStrings.emailHint,
          controller: widget.emailController,
          keyboardType: TextInputType.emailAddress,
          onChanged: widget.onEmailChanged,
          errorText: widget.emailError,
          showErrorBorder: widget.emailError != null,
        ),
        SizedBox(height: sizes.paddingMedium),

        // Phone Number Field
        AppTextField(
          label: 'Phone Number',
          hintText: 'Enter your phone number',
          controller: widget.phoneController,
          keyboardType: TextInputType.number,
          inputFormatters: kDigitsOnlyInputFormatters,
          onChanged: widget.onPhoneChanged,
          errorText: widget.phoneError,
          showErrorBorder: widget.phoneError != null,
        ),
        SizedBox(height: sizes.paddingMedium),

        // Password Field
        AppTextFieldPassword(
          label: AppStrings.passwordLabel,
          hintText: AppStrings.passwordHint,
          controller: widget.passwordController,
          onChanged: widget.onPasswordChanged,
        ),
        if (widget.passwordError != null && widget.passwordError!.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: sizes.paddingSmall),
            child: Text(
              widget.passwordError!,
              style: TextStyle(
                fontSize: sizes.fontXSmall,
                color: Color(0xFFDC2626),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        SizedBox(height: sizes.paddingMedium),

        // Confirm Password Field
        AppTextFieldPassword(
          label: 'Confirm Password',
          hintText: 'Confirm your password',
          controller: widget.confirmPasswordController,
          onChanged: widget.onConfirmPasswordChanged,
        ),
        if (widget.confirmPasswordError != null && widget.confirmPasswordError!.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: sizes.paddingSmall),
            child: Text(
              widget.confirmPasswordError!,
              style: TextStyle(
                fontSize: sizes.fontXSmall,
                color: Color(0xFFDC2626),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}