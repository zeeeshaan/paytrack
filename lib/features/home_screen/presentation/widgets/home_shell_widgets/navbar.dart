import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: sizes.paddingMedium,
            vertical: sizes.paddingSmall,
          ),
          child: GNav(
            selectedIndex: currentIndex,
            onTabChange: onTap,
            haptic: true,
            gap: sizes.paddingSmall,
            backgroundColor: Colors.transparent,
            activeColor: AppColors.white,
            color: AppColors.darkGray,
            iconSize: sizes.scale(24, tabletSize: 28),
            padding: EdgeInsets.symmetric(
              horizontal: sizes.paddingMedium,
              vertical: sizes.paddingSmall + 2,
            ),
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            tabBackgroundColor: AppColors.primaryDarkest,
            tabBorderRadius: 14,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            textStyle: TextStyle(
              fontSize: sizes.fontSmall,
              fontWeight: FontWeight.w600,
            ),
            tabs: _buildTabs(isIOS),
          ),
        ),
      ),
    );
  }

  List<GButton> _buildTabs(bool isIOS) {
    if (isIOS) {
      return [
        GButton(
          icon: CupertinoIcons.house,
          text: AppStrings.navHome,
        ),
        GButton(
          icon: CupertinoIcons.doc_text,
          text: AppStrings.navReceipts,
        ),
        GButton(
          icon: CupertinoIcons.settings,
          text: AppStrings.navSettings,
        ),
      ];
    }

    return [
      GButton(
        icon: Icons.home_rounded,
        text: AppStrings.navHome,
      ),
      GButton(
        icon: Icons.receipt_long_rounded,
        text: AppStrings.navReceipts,
      ),
      GButton(
        icon: Icons.settings_rounded,
        text: AppStrings.navSettings,
      ),
    ];
  }
}
