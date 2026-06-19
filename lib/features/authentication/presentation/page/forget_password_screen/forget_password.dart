import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/authentication/domain/forgot_password_bloc/forgot_password_bloc.dart';
import 'package:paytrack/features/authentication/domain/forgot_password_bloc/forgot_password_event.dart';
import 'package:paytrack/features/authentication/domain/forgot_password_bloc/forgot_password_state.dart';
import 'package:paytrack/features/authentication/presentation/page/login_screen/login_screen.dart';
import 'package:paytrack/shared/app_widgets/app_toast.dart';

import '../../widgets/forget_password_widgets/back_button/button.dart';
import '../../widgets/forget_password_widgets/email_field/field.dart';
import '../../widgets/forget_password_widgets/header/header.dart';
import '../../widgets/forget_password_widgets/send_button/button.dart';
import '../../widgets/forget_password_widgets/success_dialog/dialog.dart';

/// Forgot password screen — UI only.
/// Business logic lives in [ForgotPasswordBloc].
class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ForgotPasswordBloc(),
      child: const _ForgotPasswordView(),
    );
  }
}

class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView();

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  final emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  void _onSendResetLinkPressed() {
    context.read<ForgotPasswordBloc>().add(
          ForgotPasswordSubmitted(email: emailController.text),
        );
  }

  void _handleBackToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return BlocListener<ForgotPasswordBloc, ForgotPasswordState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) async {
        if (state.status == ForgotPasswordStatus.success) {
          await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => ForgotPasswordSuccessDialog(
              email: state.submittedEmail,
              onBackToLogin: () {
                Navigator.of(context).pop();
                _handleBackToLogin();
              },
            ),
          );
          return;
        }

        if (state.status == ForgotPasswordStatus.failure) {
          await AppToast.error(
            context,
            message: state.failureMessage ??
                'Failed to send reset link. Please try again.',
          );
          return;
        }

        if (state.status == ForgotPasswordStatus.validationError) {
          await AppToast.error(
            context,
            message: 'Please enter a valid email address',
          );
        }
      },
      child: BlocBuilder<ForgotPasswordBloc, ForgotPasswordState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: const Color(0xFFF9FAFB),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: sizes.isPhone
                      ? sizes.paddingMedium
                      : sizes.paddingXLarge,
                ),
                child: Column(
                  children: [
                    const ForgotPasswordHeader(),
                    ForgotPasswordEmailField(
                      emailController: emailController,
                      emailError: state.emailError,
                      onEmailChanged: (_) {},
                    ),
                    ForgotPasswordSendButton(
                      onPressed: _onSendResetLinkPressed,
                      isLoading: state.isLoading,
                      isEnabled: !state.isLoading,
                    ),
                    ForgotPasswordBackButton(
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
