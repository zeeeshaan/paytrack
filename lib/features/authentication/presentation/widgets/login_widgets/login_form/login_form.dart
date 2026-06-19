import 'package:flutter/material.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/responsive/app_responsive.dart';
import '../../../../../../shared/app_widgets/textfield.dart';

class LoginFormFields extends StatefulWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final String? emailError;
  final String? passwordError;
  final bool rememberMe;
  final ValueChanged<bool> onRememberMeChanged;
  final Function(String) onEmailChanged;
  final Function(String) onPasswordChanged;
  final VoidCallback onForgotPassword;

  const LoginFormFields({
    super.key,
    required this.emailController,
    required this.passwordController,
    this.emailError,
    this.passwordError,
    required this.rememberMe,
    required this.onRememberMeChanged,
    required this.onEmailChanged,
    required this.onPasswordChanged,
    required this.onForgotPassword,
  });

  @override
  State<LoginFormFields> createState() => _LoginFormFieldsState();
}

class _LoginFormFieldsState extends State<LoginFormFields> {
  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Column(
      children: [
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
        AppTextFieldPassword(
          label: AppStrings.passwordLabel,
          hintText: AppStrings.passwordHint,
          controller: widget.passwordController,
          onChanged: widget.onPasswordChanged,
        ),
        if (widget.passwordError != null && widget.passwordError!.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: sizes.paddingSmall),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                widget.passwordError!,
                style: TextStyle(
                  fontSize: sizes.fontXSmall,
                  color: const Color(0xFFDC2626),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        SizedBox(height: sizes.paddingSmall),
        Row(
          children: [
            SizedBox(
              height: 24,
              width: 24,
              child: Checkbox(
                value: widget.rememberMe,
                activeColor: const Color(0xFF1E40AF),
                onChanged: (value) {
                  widget.onRememberMeChanged(value ?? false);
                },
              ),
            ),
            SizedBox(width: sizes.paddingSmall),
            GestureDetector(
              onTap: () => widget.onRememberMeChanged(!widget.rememberMe),
              child: Text(
                AppStrings.rememberMe,
                style: TextStyle(
                  fontSize: sizes.fontSmall,
                  color: const Color(0xFF374151),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: widget.onForgotPassword,
              child: Text(
                AppStrings.forgotPassword,
                style: TextStyle(
                  fontSize: sizes.fontSmall,
                  color: const Color(0xFF1E40AF),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
