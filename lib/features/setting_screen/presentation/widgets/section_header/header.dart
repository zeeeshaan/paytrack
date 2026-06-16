import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';

class SettingSectionHeader extends StatelessWidget {
  final String title;

  const SettingSectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Padding(
      padding: EdgeInsets.only(
        left: sizes.paddingSmall,
        bottom: sizes.paddingSmall,
        top: sizes.paddingSmall,
      ),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: sizes.fontSmall,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          color: AppColors.primaryBlue,
        ),
      ),
    );
  }
}
