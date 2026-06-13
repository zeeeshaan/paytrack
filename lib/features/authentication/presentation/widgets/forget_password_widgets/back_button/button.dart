import 'package:flutter/material.dart';
import '../../../../../../core/responsive/app_responsive.dart';

class ForgotPasswordBackButton extends StatelessWidget {
  final VoidCallback onBackPressed;

  const ForgotPasswordBackButton({
    Key? key,
    required this.onBackPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Padding(
      padding: EdgeInsets.only(top: sizes.paddingXLarge),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.arrow_back,
            size: sizes.fontRegular,
            color: Color(0xFF1E40AF),
          ),
          SizedBox(width: sizes.paddingSmall),
          GestureDetector(
            onTap: onBackPressed,
            child: Text(
              'Back to Login',
              style: TextStyle(
                fontSize: sizes.fontRegular,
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