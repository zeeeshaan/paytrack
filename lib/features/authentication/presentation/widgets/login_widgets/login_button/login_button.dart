import 'package:flutter/material.dart';

import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/responsive/app_responsive.dart';
import '../../../../../../shared/app_widgets/app_button.dart';
class LoginSignInButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isEnabled;

  const LoginSignInButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Column(
      children: [
        SizedBox(height: sizes.paddingLarge),
        AppButton(
          text: AppStrings.signInButton,
          onPressed: isEnabled && !isLoading ? onPressed : null,
          type: ButtonType.primary,
          size: ButtonSize.large,
          isLoading: isLoading,
          isEnabled: isEnabled,
          width: sizes.isPhone ? sizes.screenWidth * 0.9 : null,
        ),
      ],
    );
  }
}