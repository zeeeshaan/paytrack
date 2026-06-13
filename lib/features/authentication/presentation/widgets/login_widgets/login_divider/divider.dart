import 'package:flutter/material.dart';

import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/responsive/app_responsive.dart';

class LoginDivider extends StatelessWidget {
  const LoginDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: sizes.paddingMedium),
      child: Row(
        children: [
          Expanded(
            child: Divider(
              color: Color(0xFFE5E7EB),
              thickness: 1,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: sizes.paddingSmall),
            child: Text(
              AppStrings.orText,
              style: TextStyle(
                fontSize: sizes.fontSmall,
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Divider(
              color: Color(0xFFE5E7EB),
              thickness: 1,
            ),
          ),
        ],
      ),
    );
  }
}