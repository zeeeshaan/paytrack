import 'package:flutter/material.dart';
import '../../../../../../core/constants/app_color.dart';
import '../../../../../../core/responsive/app_responsive.dart';
import '../../../../../../shared/app_widgets/app_button.dart';

class ForgotPasswordSuccessDialog extends StatelessWidget {
  final String email;
  final VoidCallback onBackToLogin;

  const ForgotPasswordSuccessDialog({
    Key? key,
    required this.email,
    required this.onBackToLogin,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      backgroundColor: Colors.white,
      contentPadding: EdgeInsets.all(sizes.paddingXLarge),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Success Icon
          Container(
            width: sizes.scale(80, tabletSize: 100),
            height: sizes.scale(80, tabletSize: 100),
            decoration: BoxDecoration(
              color: AppColors.emeraldGreen.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle,
              color: AppColors.emeraldGreen,
              size: sizes.scale(50, tabletSize: 60),
            ),
          ),
          SizedBox(height: sizes.paddingXLarge),

          // Title
          Text(
            'Check Your Email',
            style: TextStyle(
              fontSize: sizes.scale(24, tabletSize: 28),
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: sizes.paddingMedium),

          // Message
          Text(
            'We\'ve sent a password reset link to',
            style: TextStyle(
              fontSize: sizes.fontSmall,
              color: AppColors.darkGray,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: sizes.paddingSmall),

          // Email
          Text(
            email,
            style: TextStyle(
              fontSize: sizes.fontMedium,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryBlue,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: sizes.paddingMedium),

          // Additional Info
          Container(
            padding: EdgeInsets.all(sizes.paddingMedium),
            decoration: BoxDecoration(
              color: Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Open the link on this phone where PayTrack is installed. The app will open so you can set a new password. Check spam if you do not see the email.',
              style: TextStyle(
                fontSize: sizes.fontSmall,
                color: AppColors.darkGray,
                fontWeight: FontWeight.w400,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: sizes.paddingXLarge),

          // Back to Login Button
          AppButton(
            text: 'Back to Login',
            onPressed: onBackToLogin,
            type: ButtonType.primary,
            size: ButtonSize.large,
            width: double.infinity,
          ),
        ],
      ),
    );
  }
}