import 'package:flutter/material.dart';
import '../../../../../../core/constants/app_assets.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/responsive/app_responsive.dart';

class LoginSocialButtons extends StatelessWidget {
  final VoidCallback onGooglePressed;
  final VoidCallback onApplePressed;
  final bool isLoading;

  const LoginSocialButtons({
    super.key,
    required this.onGooglePressed,
    required this.onApplePressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Column(
      children: [
        // Google Button
        SizedBox(
          width: sizes.isPhone ? sizes.screenWidth * 0.9 : null,
          height: sizes.buttonHeight,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Color(0xFFE5E7EB), width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: !isLoading ? onGooglePressed : null,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Google Icon/Image
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Image.asset(
                    AppConstants.googleIcon,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.g_translate, size: 20);
                    },
                  ),
                ),
                SizedBox(width: sizes.paddingMedium),
                Text(
                  AppStrings.continueWithGoogle,
                  style: TextStyle(
                    fontSize: sizes.fontRegular,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111827),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: sizes.paddingSmall),
        // Apple Button
        SizedBox(
          width: sizes.isPhone ? sizes.screenWidth * 0.9 : null,
          height: sizes.buttonHeight,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF1A1A1A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: !isLoading ? onApplePressed : null,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Apple Icon/Image
                Container(
                  width: 24,
                  height: 24,
                  child: Image.asset(
                    AppConstants.appleIcon,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.apple, size: 20);
                    },
                  ),
                ),
                SizedBox(width: sizes.paddingMedium),
                Text(
                  AppStrings.continueWithApple,
                  style: TextStyle(
                    fontSize: sizes.fontRegular,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}