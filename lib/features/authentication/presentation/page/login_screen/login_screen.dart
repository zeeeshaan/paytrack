import 'package:flutter/material.dart';
import 'package:paytrack/features/authentication/presentation/page/forget_password_screen/forget_password.dart';
import 'package:paytrack/features/authentication/presentation/page/signup_screen/signup_screen.dart';

import '../../../../../core/constants/app_assets.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/responsive/app_responsive.dart';
import '../../../../../shared/app_widgets/app_toast.dart';
import '../../widgets/login_widgets/header/header.dart';
import '../../widgets/login_widgets/login_button/login_button.dart';
import '../../widgets/login_widgets/login_divider/divider.dart';
import '../../widgets/login_widgets/login_form/login_form.dart';
import '../../widgets/login_widgets/login_link/singup_link.dart';
import '../../widgets/login_widgets/social_buttons/socail_button.dart';
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String? emailError;
  String? passwordError;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    // Fix: Wrap validation methods in callbacks with no parameters
    emailController.addListener(() => _validateEmail(emailController.text));
    passwordController.addListener(() => _validatePassword(passwordController.text));
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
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

  void _validatePassword(String value) {
    setState(() {
      if (value.isEmpty) {
        passwordError = AppStrings.passwordRequired;
      } else if (value.length < AppConstants.minPasswordLength) {
        passwordError = AppStrings.passwordMinLength;
      } else {
        passwordError = null;
      }
    });
  }

  bool _isValidEmail(String email) {
    final regex = RegExp(AppConstants.emailRegex);
    return regex.hasMatch(email);
  }

  Future<void> _handleSignIn() async {
    // Validate fields
    if (emailController.text.isEmpty) {
      _validateEmail('');
      return;
    }
    if (passwordController.text.isEmpty) {
      _validatePassword('');
      return;
    }

    if (emailError != null || passwordError != null) {
      await AppToast.error(
        context,
        message: 'Please fix errors before signing in',
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // TODO: Implement actual login logic here
      await Future.delayed(Duration(seconds: 2));

      if (mounted) {
        await AppToast.success(
          context,
          message: AppStrings.loginSuccess,
        );
        Navigator.of(context).pushReplacementNamed('/home');
      }
    } catch (e) {
      if (mounted) {
        await AppToast.error(
          context,
          message: AppStrings.loginFailed,
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _handleGoogleLogin() async {
    setState(() => isLoading = true);

    try {
      // TODO: Implement Google login logic here
      await Future.delayed(Duration(seconds: 2));

      if (mounted) {
        await AppToast.success(context, message: 'Google login successful!');
      }
    } catch (e) {
      if (mounted) {
        await AppToast.error(context, message: 'Google login failed');
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _handleAppleLogin() async {
    setState(() => isLoading = true);

    try {
      // TODO: Implement Apple login logic here
      await Future.delayed(Duration(seconds: 2));

      if (mounted) {
        await AppToast.success(context, message: 'Apple login successful!');
      }
    } catch (e) {
      if (mounted) {
        await AppToast.error(context, message: 'Apple login failed');
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _handleForgotPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()),
    );
  }

  void _handleSignUp() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SignupScreen()),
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
              LoginHeader(),

              // Form Fields - Email, Password, Forgot Password
              LoginFormFields(
                emailController: emailController,
                passwordController: passwordController,
                emailError: emailError,
                passwordError: passwordError,
                onEmailChanged: _validateEmail,
                onPasswordChanged: _validatePassword,
                onForgotPassword: _handleForgotPassword,
              ),

              // Sign In Button
              LoginSignInButton(
                onPressed: _handleSignIn,
                isLoading: isLoading,
                isEnabled: !isLoading,
              ),

              // OR Divider
              LoginDivider(),

              // Google & Apple Buttons
              LoginSocialButtons(
                onGooglePressed: _handleGoogleLogin,
                onApplePressed: _handleAppleLogin,
                isLoading: isLoading,
              ),

              // Sign Up Link
              LoginSignUpLink(
                onSignUpTapped: _handleSignUp,
              ),

              SizedBox(height: sizes.paddingXLarge),
            ],
          ),
        ),
      ),
    );
  }
}