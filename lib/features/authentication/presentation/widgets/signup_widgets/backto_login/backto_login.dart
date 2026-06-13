import 'package:flutter/material.dart';
import '../../../../../../core/responsive/app_responsive.dart';

class SignupBackToLogin extends StatelessWidget {
  final VoidCallback onBackPressed;

  const SignupBackToLogin({
    super.key,
    required this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Padding(
      padding: EdgeInsets.only(top: sizes.paddingXLarge),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Already have an account? ',
            style: TextStyle(
              fontSize: sizes.fontSmall,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
          GestureDetector(
            onTap: onBackPressed,
            child: Text(
              'Sign In',
              style: TextStyle(
                fontSize: sizes.fontSmall,
                color: Color(0xFF1E40AF),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}