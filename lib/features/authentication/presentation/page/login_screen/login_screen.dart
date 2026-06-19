import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/authentication/data/models/auth_destination.dart';
import 'package:paytrack/features/authentication/domain/login_bloc/login_bloc.dart';
import 'package:paytrack/features/authentication/domain/login_bloc/login_event.dart';
import 'package:paytrack/features/authentication/domain/login_bloc/login_state.dart';
import 'package:paytrack/features/authentication/presentation/page/forget_password_screen/forget_password.dart';
import 'package:paytrack/features/authentication/presentation/page/signup_screen/signup_screen.dart';
import 'package:paytrack/features/business_setup/presentation/page/business_setup.dart';
import 'package:paytrack/features/home_screen/presentation/page/home_shell_screen.dart';
import 'package:paytrack/shared/app_widgets/app_toast.dart';

import '../../widgets/login_widgets/header/header.dart';
import '../../widgets/login_widgets/login_button/login_button.dart';
import '../../widgets/login_widgets/login_form/login_form.dart';
import '../../widgets/login_widgets/login_link/singup_link.dart';

/// Login screen — UI only.
/// Business logic lives in [LoginBloc].
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginBloc()..add(const LoginInitialized()),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool _didPrefillEmail = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _prefillEmailIfNeeded(LoginState state) {
    if (_didPrefillEmail || state.savedEmail.isEmpty) return;

    emailController.text = state.savedEmail;
    _didPrefillEmail = true;
  }

  void _onSignInPressed(LoginState state) {
    context.read<LoginBloc>().add(
          LoginSubmitted(
            email: emailController.text,
            password: passwordController.text,
            rememberMe: state.rememberMe,
          ),
        );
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

  void _navigateAfterLogin(AuthDestination destination) {
    final Widget nextScreen;

    switch (destination) {
      case AuthDestination.businessSetup:
        nextScreen = const BusinessSetupScreen();
      case AuthDestination.home:
        nextScreen = const HomeShellScreen();
      case AuthDestination.login:
        return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => nextScreen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return BlocListener<LoginBloc, LoginState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) async {
        _prefillEmailIfNeeded(state);

        if (state.status == LoginStatus.success && state.destination != null) {
          await AppToast.success(
            context,
            message: AppStrings.loginSuccess,
          );

          if (!context.mounted) return;
          _navigateAfterLogin(state.destination!);
          return;
        }

        if (state.status == LoginStatus.failure) {
          await AppToast.error(
            context,
            message: state.failureMessage ?? AppStrings.loginFailed,
          );
          return;
        }

        if (state.status == LoginStatus.validationError) {
          await AppToast.error(
            context,
            message: 'Please fix errors before signing in',
          );
        }
      },
      child: BlocBuilder<LoginBloc, LoginState>(
        builder: (context, state) {
          _prefillEmailIfNeeded(state);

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
                    const LoginHeader(),
                    LoginFormFields(
                      emailController: emailController,
                      passwordController: passwordController,
                      emailError: state.emailError,
                      passwordError: state.passwordError,
                      rememberMe: state.rememberMe,
                      onRememberMeChanged: (value) {
                        context
                            .read<LoginBloc>()
                            .add(LoginRememberMeChanged(value));
                      },
                      onEmailChanged: (_) {},
                      onPasswordChanged: (_) {},
                      onForgotPassword: _handleForgotPassword,
                    ),
                    LoginSignInButton(
                      onPressed: () => _onSignInPressed(state),
                      isLoading: state.isLoading,
                      isEnabled: !state.isLoading,
                    ),
                    LoginSignUpLink(
                      onSignUpTapped: _handleSignUp,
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
