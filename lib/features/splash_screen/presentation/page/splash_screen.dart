import 'package:flutter/material.dart';
import 'package:paytrack/features/authentication/presentation/page/login_screen/login_screen.dart';

import '../../../../core/responsive/app_responsive.dart';
import '../widgets/gradient_bg/splash_bg.dart';
import '../widgets/loading_dots/dots.dart';
import '../widgets/logo/splash_logo.dart';
import '../widgets/splash_app_title/app_title.dart';
import '../widgets/tag_line/tag_line.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToLogin();
  }

  void _navigateToLogin() {
    Future.delayed(Duration(seconds: 4), () {
      if (mounted) {
        Navigator.of(context).push(MaterialPageRoute(builder: (context)=>LoginScreen()));
      }
    });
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
                  SplashLogo(),
                  SizedBox(height: sizes.scale(40, tabletSize: 60)),
                  SplashAppTitle(title: 'PayTrack'),
                  SizedBox(height: sizes.paddingMedium),
                  SplashTagline(tagline: 'PAYMENTS, PERFECTED'),
                  SizedBox(height: sizes.scale(80, tabletSize: 120)),
                  SplashLoadingDots(),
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