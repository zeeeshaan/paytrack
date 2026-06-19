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
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    const navBorderColor = Color(0xFFD1D5DB);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        sizes.paddingMedium,
        sizes.paddingXSmall,
        sizes.paddingMedium,
        bottomInset,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: navBorderColor,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDarkest.withValues(alpha: 0.1),
              blurRadius: 24,
              offset: const Offset(0, 8),
              spreadRadius: -4,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: sizes.paddingSmall,
                vertical: sizes.paddingSmall + 2,
              ),
              child: GNav(
                selectedIndex: currentIndex,
                onTabChange: onTap,
                haptic: true,
                gap: sizes.paddingSmall,
                backgroundColor: Colors.transparent,
                activeColor: AppColors.white,
                color: const Color(0xFF9CA3AF),
                iconSize: sizes.scale(22, tabletSize: 26),
                padding: EdgeInsets.symmetric(
                  horizontal: sizes.paddingLarge,
                  vertical: sizes.paddingMedium,
                ),
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                tabBackgroundColor: AppColors.primaryDarkest,
                tabBorderRadius: 22,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                textStyle: TextStyle(
                  fontSize: sizes.fontSmall,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
                tabs: _buildTabs(isIOS),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<GButton> _buildTabs(bool isIOS) {
    if (isIOS) {
      return [
        GButton(
          icon: CupertinoIcons.house_fill,
          text: AppStrings.navHome,
        ),
        GButton(
          icon: CupertinoIcons.doc_text_fill,
          text: AppStrings.navReceipts,
        ),
        GButton(
          icon: CupertinoIcons.settings_solid,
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
