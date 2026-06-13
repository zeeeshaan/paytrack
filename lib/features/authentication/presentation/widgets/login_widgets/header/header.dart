import 'package:flutter/material.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/responsive/app_responsive.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Column(
      children: [
        SizedBox(height: sizes.paddingXLarge),
        // Logo
        Container(
          width: sizes.scale(80, tabletSize: 100),
          height: sizes.scale(80, tabletSize: 100),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1E40AF), Color(0xFF059669)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            Icons.receipt_long,
            color: Colors.white,
            size: sizes.scale(40, tabletSize: 50),
          ),
        ),
        SizedBox(height: sizes.paddingXLarge),
        // Title
        Text(
          AppStrings.welcomeBack,
          style: TextStyle(
            fontSize: sizes.scale(28, tabletSize: 36),
            fontWeight: FontWeight.bold,
            color: Color(0xFF111827),
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: sizes.paddingSmall),
        // Subtitle
        Text(
          AppStrings.signInSubtitle,
          style: TextStyle(
            fontSize: sizes.scale(14, tabletSize: 16),
            color: Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: sizes.paddingXLarge),
      ],
    );
  }
}