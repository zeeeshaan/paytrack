import 'package:flutter/material.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/responsive/app_responsive.dart';

class LoginSignUpLink extends StatelessWidget {
  final VoidCallback onSignUpTapped;

  const LoginSignUpLink({
    super.key,
    required this.onSignUpTapped,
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
            AppStrings.dontHaveAccount,
            style: TextStyle(
              fontSize: sizes.fontSmall,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
          GestureDetector(
            onTap: onSignUpTapped,
            child: Text(
              AppStrings.signUpText,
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