import 'package:flutter/material.dart';
import 'package:paytrack/core/services/auth/auth_recovery_handler.dart';
import 'package:paytrack/features/authentication/data/models/auth_destination.dart';
import 'package:paytrack/features/authentication/data/repo/auth_repository.dart';
import 'package:paytrack/features/authentication/presentation/page/login_screen/login_screen.dart';
import 'package:paytrack/features/authentication/presentation/page/reset_password_screen/reset_password_screen.dart';
import 'package:paytrack/features/business_setup/presentation/page/business_setup.dart';
import 'package:paytrack/features/home_screen/presentation/page/home_shell_screen.dart';

import '../../../../core/responsive/app_responsive.dart';
import '../widgets/gradient_bg/splash_bg.dart';
import '../widgets/loading_dots/dots.dart';
import '../widgets/logo/splash_logo.dart';
import '../widgets/splash_app_title/app_title.dart';
import '../widgets/tag_line/tag_line.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthRepository _authRepository = AuthRepository();

  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    // Keep splash visible while checking stored session.
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    if (AuthRecoveryHandler.isRecoveryMode) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const ResetPasswordScreen()),
      );
      return;
    }

    try {
      final destination = await _authRepository.resolveAuthDestination();
      if (!mounted) return;

      final Widget nextScreen;
      switch (destination) {
        case AuthDestination.login:
          nextScreen = const LoginScreen();
        case AuthDestination.businessSetup:
          nextScreen = const BusinessSetupScreen();
        case AuthDestination.home:
          nextScreen = const HomeShellScreen();
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => nextScreen),
      );
    } catch (_) {
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Scaffold(
      body: SplashGradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: sizes.screenHeight * 0.05),
                  const SplashLogo(),
                  SizedBox(height: sizes.scale(40, tabletSize: 60)),
                  const SplashAppTitle(title: 'PayTrack'),
                  SizedBox(height: sizes.paddingMedium),
                  const SplashTagline(tagline: 'PAYMENTS, PERFECTED'),
                  SizedBox(height: sizes.scale(80, tabletSize: 120)),
                  const SplashLoadingDots(),
                  SizedBox(height: sizes.screenHeight * 0.05),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
