import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/core/services/auth/auth_recovery_handler.dart';
import 'package:paytrack/features/authentication/domain/reset_password_bloc/reset_password_bloc.dart';
import 'package:paytrack/features/authentication/domain/reset_password_bloc/reset_password_event.dart';
import 'package:paytrack/features/authentication/domain/reset_password_bloc/reset_password_state.dart';
import 'package:paytrack/features/authentication/presentation/page/login_screen/login_screen.dart';
import 'package:paytrack/shared/app_widgets/app_button.dart';
import 'package:paytrack/shared/app_widgets/app_toast.dart';
import 'package:paytrack/shared/app_widgets/textfield.dart';

/// Shown when user opens password-reset link from email.
class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ResetPasswordBloc(),
      child: const _ResetPasswordView(),
    );
  }
}

class _ResetPasswordView extends StatefulWidget {
  const _ResetPasswordView();

  @override
  State<_ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<_ResetPasswordView> {
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void _onSubmitPressed() {
    context.read<ResetPasswordBloc>().add(
          ResetPasswordSubmitted(
            password: passwordController.text,
            confirmPassword: confirmPasswordController.text,
          ),
        );
  }

  void _goToLogin() {
    AuthRecoveryHandler.clearRecoveryMode();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return BlocListener<ResetPasswordBloc, ResetPasswordState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) async {
        if (state.status == ResetPasswordStatus.success) {
          await AppToast.success(
            context,
            message: 'Password updated successfully!',
          );
          if (!context.mounted) return;
          _goToLogin();
          return;
        }

        if (state.status == ResetPasswordStatus.failure) {
          await AppToast.error(
            context,
            message: state.failureMessage ??
                'Failed to reset password. Please try again.',
          );
          return;
        }

        if (state.status == ResetPasswordStatus.validationError) {
          await AppToast.error(
            context,
            message: 'Please fix errors before continuing',
          );
        }
      },
      child: BlocBuilder<ResetPasswordBloc, ResetPasswordState>(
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: sizes.paddingXLarge),
                    Text(
                      'Reset Password',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: sizes.scale(28, tabletSize: 32),
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF111827),
                      ),
                    ),
                    SizedBox(height: sizes.paddingSmall),
                    Text(
                      'Enter your new password below',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: sizes.fontSmall,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                    SizedBox(height: sizes.paddingXLarge),
                    AppTextFieldPassword(
                      label: AppStrings.passwordLabel,
                      hintText: 'Enter new password',
                      controller: passwordController,
                      onChanged: (_) {},
                    ),
                    if (state.passwordError != null)
                      Padding(
                        padding: EdgeInsets.only(top: sizes.paddingSmall),
                        child: Text(
                          state.passwordError!,
                          style: TextStyle(
                            fontSize: sizes.fontXSmall,
                            color: const Color(0xFFDC2626),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    SizedBox(height: sizes.paddingMedium),
                    AppTextFieldPassword(
                      label: 'Confirm Password',
                      hintText: 'Confirm new password',
                      controller: confirmPasswordController,
                      onChanged: (_) {},
                    ),
                    if (state.confirmPasswordError != null)
                      Padding(
                        padding: EdgeInsets.only(top: sizes.paddingSmall),
                        child: Text(
                          state.confirmPasswordError!,
                          style: TextStyle(
                            fontSize: sizes.fontXSmall,
                            color: const Color(0xFFDC2626),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    SizedBox(height: sizes.paddingXLarge),
                    AppButton(
                      text: 'Update Password',
                      onPressed: state.isLoading ? null : _onSubmitPressed,
                      type: ButtonType.primary,
                      size: ButtonSize.large,
                      isLoading: state.isLoading,
                      isEnabled: !state.isLoading,
                      width: sizes.isPhone ? sizes.screenWidth * 0.9 : null,
                    ),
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
