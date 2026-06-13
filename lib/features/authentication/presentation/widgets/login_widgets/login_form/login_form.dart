import 'package:flutter/material.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/responsive/app_responsive.dart';
import '../../../../../../shared/app_widgets/textfield.dart';

class LoginFormFields extends StatefulWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final String? emailError;
  final String? passwordError;
  final Function(String) onEmailChanged;
  final Function(String) onPasswordChanged;
  final VoidCallback onForgotPassword;

  const LoginFormFields({
    Key? key,
    required this.emailController,
    required this.passwordController,
    this.emailError,
    this.passwordError,
    required this.onEmailChanged,
    required this.onPasswordChanged,
    required this.onForgotPassword,
  }) : super(key: key);

  @override
  State<LoginFormFields> createState() => _LoginFormFieldsState();
}

class _LoginFormFieldsState extends State<LoginFormFields> {
  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Column(
      children: [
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
        // Password Field
        AppTextFieldPassword(
          label: AppStrings.passwordLabel,
          hintText: AppStrings.passwordHint,
          controller: widget.passwordController,
          onChanged: widget.onPasswordChanged,
        ),
        SizedBox(height: sizes.paddingSmall),
        // Forgot Password Link
        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: widget.onForgotPassword,
            child: Text(
              AppStrings.forgotPassword,
              style: TextStyle(
                fontSize: sizes.fontSmall,
                color: Color(0xFF1E40AF),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}