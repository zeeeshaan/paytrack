import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/authentication/domain/signup_bloc/signup_bloc.dart';
import 'package:paytrack/features/authentication/domain/signup_bloc/signup_event.dart';
import 'package:paytrack/features/authentication/domain/signup_bloc/signup_state.dart';
import 'package:paytrack/features/business_setup/presentation/page/business_setup.dart';
import 'package:paytrack/shared/app_widgets/app_toast.dart';

import '../../widgets/signup_widgets/backto_login/backto_login.dart';
import '../../widgets/signup_widgets/header/header.dart';
import '../../widgets/signup_widgets/signup_button/signup_button.dart';
import '../../widgets/signup_widgets/signup_form/form.dart';

/// Signup screen — UI only.
/// Business logic lives in [SignupBloc].
class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignupBloc(),
      child: const _SignupView(),
    );
  }
}

class _SignupView extends StatefulWidget {
  const _SignupView();

  @override
  State<_SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<_SignupView> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  /// Sends form values to BLoC. Validation + API call happen there.
  void _onSignUpPressed() {
    context.read<SignupBloc>().add(
          SignupSubmitted(
            fullName: nameController.text,
            email: emailController.text,
            phone: phoneController.text,
            password: passwordController.text,
            confirmPassword: confirmPasswordController.text,
          ),
        );
  }

  void _handleBackToLogin() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return BlocListener<SignupBloc, SignupState>(
      // React only when status changes (success, failure, validation).
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) async {
        if (state.status == SignupStatus.success) {
          AppToast.success(
            context,
            message: 'Account created successfully!',
          );

          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => const BusinessSetupScreen(),
            ),
            (_) => false,
          );
          return;
        }

        if (state.status == SignupStatus.failure) {
          AppToast.error(
            context,
            message: state.failureMessage ?? 'Signup failed. Please try again.',
          );
          return;
        }

        if (state.status == SignupStatus.validationError) {
          AppToast.error(
            context,
            message: 'Please fix errors before signing up',
          );
        }
      },
      child: BlocBuilder<SignupBloc, SignupState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: const Color(0xFFF9FAFB),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal:
                      sizes.isPhone ? sizes.paddingMedium : sizes.paddingXLarge,
                ),
                child: Column(
                  children: [
                    const SignupHeader(),
                    SignupFormFields(
                      nameController: nameController,
                      emailController: emailController,
                      phoneController: phoneController,
                      passwordController: passwordController,
                      confirmPasswordController: confirmPasswordController,
                      nameError: state.nameError,
                      emailError: state.emailError,
                      phoneError: state.phoneError,
                      passwordError: state.passwordError,
                      confirmPasswordError: state.confirmPasswordError,
                      onNameChanged: (_) {},
                      onEmailChanged: (_) {},
                      onPhoneChanged: (_) {},
                      onPasswordChanged: (_) {},
                      onConfirmPasswordChanged: (_) {},
                    ),
                    SignupButton(
                      onPressed: _onSignUpPressed,
                      isLoading: state.isLoading,
                      isEnabled: !state.isLoading,
                    ),
                    SignupBackToLogin(
                      onBackPressed: _handleBackToLogin,
                    ),
                    SizedBox(height: sizes.paddingXLarge),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
