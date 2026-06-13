import 'package:flutter/material.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/responsive/app_responsive.dart';
import '../../../../../../shared/app_widgets/textfield.dart';

class ForgotPasswordEmailField extends StatelessWidget {
  final TextEditingController emailController;
  final String? emailError;
  final Function(String) onEmailChanged;

  const ForgotPasswordEmailField({
    Key? key,
    required this.emailController,
    this.emailError,
    required this.onEmailChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Column(
      children: [
        AppTextField(
          label: AppStrings.emailLabel,
          hintText: AppStrings.emailHint,
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          onChanged: onEmailChanged,
          errorText: emailError,
          showErrorBorder: emailError != null,
        ),
        SizedBox(height: sizes.paddingMedium),
        Text(
          'We will send a password reset link to this email address',
          style: TextStyle(
            fontSize: sizes.fontSmall,
            color: Color(0xFF6B7280),
            fontWeight: FontWeight.w400,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}