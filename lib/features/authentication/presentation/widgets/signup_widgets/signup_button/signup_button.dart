import 'package:flutter/material.dart';
import '../../../../../../core/responsive/app_responsive.dart';
import '../../../../../../shared/app_widgets/app_button.dart';

class SignupButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isEnabled;

  const SignupButton({
    Key? key,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Column(
      children: [
        SizedBox(height: sizes.paddingLarge),
        AppButton(
          text: 'Sign Up',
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