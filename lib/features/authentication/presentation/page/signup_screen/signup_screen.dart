import 'package:flutter/material.dart';

import '../../../../../core/constants/app_assets.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/responsive/app_responsive.dart';
import '../../../../../shared/app_widgets/app_toast.dart';
import '../../../../business_setup/presentation/page/business_setup.dart';
import '../../widgets/signup_widgets/backto_login/backto_login.dart';
import '../../widgets/signup_widgets/header/header.dart';
import '../../widgets/signup_widgets/signup_button/signup_button.dart';
import '../../widgets/signup_widgets/signup_form/form.dart';
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  String? nameError;
  String? emailError;
  String? phoneError;
  String? passwordError;
  String? confirmPasswordError;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    nameController.addListener(() => _validateName(nameController.text));
    emailController.addListener(() => _validateEmail(emailController.text));
    phoneController.addListener(() => _validatePhone(phoneController.text));
    passwordController.addListener(() => _validatePassword(passwordController.text));
    confirmPasswordController.addListener(() => _validateConfirmPassword(confirmPasswordController.text));
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void _validateName(String value) {
    setState(() {
      if (value.isEmpty) {
        nameError = 'Name is required';
      } else if (value.length < 2) {
        nameError = 'Name must be at least 2 characters';
      } else {
        nameError = null;
      }
    });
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

  void _validatePhone(String value) {
    setState(() {
      if (value.isEmpty) {
        phoneError = 'Phone number is required';
      } else if (value.length < 10) {
        phoneError = 'Phone number must be at least 10 digits';
      } else {
        phoneError = null;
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

  void _validateConfirmPassword(String value) {
    setState(() {
      if (value.isEmpty) {
        confirmPasswordError = 'Confirm password is required';
      } else if (value != passwordController.text) {
        confirmPasswordError = 'Passwords do not match';
      } else {
        confirmPasswordError = null;
      }
    });
  }

  bool _isValidEmail(String email) {
    final regex = RegExp(AppConstants.emailRegex);
    return regex.hasMatch(email);
  }

  bool _isValidPhone(String phone) {
    // Remove non-numeric characters
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    return cleanPhone.length >= 10;
  }

  Future<void> _handleSignUp() async {
    // Validate all fields
    if (nameController.text.isEmpty) {
      _validateName('');
      return;
    }
    if (emailController.text.isEmpty) {
      _validateEmail('');
      return;
    }
    if (phoneController.text.isEmpty) {
      _validatePhone('');
      return;
    }
    if (passwordController.text.isEmpty) {
      _validatePassword('');
      return;
    }
    if (confirmPasswordController.text.isEmpty) {
      _validateConfirmPassword('');
      return;
    }

    if (nameError != null ||
        emailError != null ||
        phoneError != null ||
        passwordError != null ||
        confirmPasswordError != null) {
      await AppToast.error(
        context,
        message: 'Please fix errors before signing up',
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // TODO: Implement actual signup logic here
      await Future.delayed(Duration(seconds: 2));

      if (mounted) {
        await AppToast.success(
          context,
          message: 'Account created successfully!',
        );
        // Navigate to business setup screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const BusinessSetupScreen(),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        await AppToast.error(
          context,
          message: 'Signup failed. Please try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }
  void _handleBackToLogin() {
    Navigator.of(context).pop();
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
              SignupHeader(),

              // Form Fields - Name, Email, Phone, Password, Confirm Password
              SignupFormFields(
                nameController: nameController,
                emailController: emailController,
                phoneController: phoneController,
                passwordController: passwordController,
                confirmPasswordController: confirmPasswordController,
                nameError: nameError,
                emailError: emailError,
                phoneError: phoneError,
                passwordError: passwordError,
                confirmPasswordError: confirmPasswordError,
                onNameChanged: _validateName,
                onEmailChanged: _validateEmail,
                onPhoneChanged: _validatePhone,
                onPasswordChanged: _validatePassword,
                onConfirmPasswordChanged: _validateConfirmPassword,
              ),

              // Sign Up Button
              SignupButton(
                onPressed: _handleSignUp,
                isLoading: isLoading,
                isEnabled: !isLoading,
              ),

              // Back to Login Link
              SignupBackToLogin(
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