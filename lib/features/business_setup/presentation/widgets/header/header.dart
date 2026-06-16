import 'package:flutter/material.dart';
import '../../../../../core/responsive/app_responsive.dart';

class BusinessSetupHeader extends StatelessWidget {
  const BusinessSetupHeader({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Column(
      children: [
        SizedBox(height: sizes.paddingMedium),
        Text(
          'Set Up Your Business',
          style: TextStyle(
            fontSize: sizes.scale(28, tabletSize: 36),
            fontWeight: FontWeight.bold,
            color: Color(0xFF111827),
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: sizes.paddingSmall),
        Text(
          'This information will appear on your receipts.',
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