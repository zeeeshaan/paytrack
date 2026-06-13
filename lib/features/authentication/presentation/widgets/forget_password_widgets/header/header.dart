import 'package:flutter/material.dart';
import '../../../../../../core/responsive/app_responsive.dart';

class ForgotPasswordHeader extends StatelessWidget {
  const ForgotPasswordHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Column(
      children: [
        SizedBox(height: sizes.paddingMedium),
        // Logo
        Container(
          width: sizes.scale(70, tabletSize: 90),
          height: sizes.scale(70, tabletSize: 90),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1E40AF), Color(0xFF059669)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(
            Icons.lock_outline,
            color: Colors.white,
            size: sizes.scale(35, tabletSize: 45),
          ),
        ),
        SizedBox(height: sizes.paddingLarge),
        // Title
        Text(
          'Forgot Password?',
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
          'Enter your email address and we\'ll send you a link to reset your password',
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