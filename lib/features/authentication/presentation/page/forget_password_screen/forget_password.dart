import 'package:flutter/material.dart';
import '../../../../../core/constants/app_assets.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/responsive/app_responsive.dart';
import '../../../../../shared/app_widgets/app_toast.dart';
import '../../widgets/forget_password_widgets/back_button/button.dart';
import '../../widgets/forget_password_widgets/email_field/field.dart';
import '../../widgets/forget_password_widgets/header/header.dart';
import '../../widgets/forget_password_widgets/send_button/button.dart';
import '../../widgets/forget_password_widgets/success_dialog/dialog.dart';
import '../login_screen/login_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();
  String? emailError;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    emailController.addListener(() => _validateEmail(emailController.text));
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  void _validateEmail(String value) {
    setState(() {
      if (value.isEmpty) {
        emailError = AppStrings.emailRequired;
      } else if (!_isValidEmail(value)) {
        emailError = AppStrings.emailInvalid;
      } else {
        emailError = null;
      }
    });
  }

  bool _isValidEmail(String email) {
    final regex = RegExp(AppConstants.emailRegex);
    return regex.hasMatch(email);
  }

  Future<void> _handleSendResetLink() async {
    // Validate email
    if (emailController.text.isEmpty) {
      _validateEmail('');
      return;
    }

    if (emailError != null) {
      await AppToast.error(
        context,
        message: 'Please enter a valid email address',
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // TODO: Implement actual password reset API call here
      // Example: await authService.sendPasswordResetEmail(emailController.text);

      await Future.delayed(Duration(seconds: 2));

      if (mounted) {
        // Show success dialog
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => ForgotPasswordSuccessDialog(
            email: emailController.text,
            onBackToLogin: () {
              // Close dialog
              Navigator.of(context).pop();
              // Navigate back to login screen
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => const LoginScreen(),
                ),
              );
            },
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        await AppToast.error(
          context,
          message: 'Failed to send reset link. Please try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _handleBackToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Scaffold(
      backgroundColor: Color(0xFFF9FAFB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: sizes.isPhone ? sizes.paddingMedium : sizes.paddingXLarge,
          ),
          child: Column(
            children: [
              // Header - Logo, Title, Subtitle
              ForgotPasswordHeader(),

              // Email Field
              ForgotPasswordEmailField(
                emailController: emailController,
                emailError: emailError,
                onEmailChanged: _validateEmail,
              ),

              // Send Reset Link Button
              ForgotPasswordSendButton(
                onPressed: _handleSendResetLink,
                isLoading: isLoading,
                isEnabled: !isLoading,
              ),

              // Back to Login Button
              ForgotPasswordBackButton(
                onBackPressed: _handleBackToLogin,
              ),

              SizedBox(height: sizes.paddingXLarge),
            ],
          ),
        ),
      ),
    );
  }
}