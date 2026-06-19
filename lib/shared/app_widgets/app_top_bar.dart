import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_text.dart';
import 'package:paytrack/core/helper/keyboard_dismiss.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool centerTitle;
  final bool showBackButton;
  final bool useHeadingStyle;
  final VoidCallback? onBack;
  final List<Widget>? actions;

  const AppTopBar({
    super.key,
    required this.title,
    this.centerTitle = false,
    this.showBackButton = false,
    this.useHeadingStyle = false,
    this.onBack,
    this.actions,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return AppBar(
      backgroundColor: AppColors.primaryDarkest,
      foregroundColor: AppColors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: centerTitle,
      automaticallyImplyLeading: false,
      leading: showBackButton
          ? Padding(
              padding: EdgeInsets.only(left: sizes.paddingSmall),
              child: AppTopBarIconButton(
                icon: Icons.arrow_back_ios_new_rounded,
                onTap: onBack ?? () => Navigator.of(context).pop(),
              ),
            )
          : null,
      title: useHeadingStyle
          ? AppText.heading(title, color: AppColors.white)
          : AppText.title(title, color: AppColors.white),
      actions: actions,
    );
  }
}

class AppTopBarIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const AppTopBarIconButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Material(
      color: AppColors.primaryDark,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.white.withValues(alpha: 0.12),
            ),
          ),
          child: Icon(
            icon,
            size: sizes.fontMedium,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }
}

class AppPage extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Color? backgroundColor;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;

  const AppPage({
    super.key,
    this.appBar,
    required this.body,
    this.backgroundColor,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
  });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: backgroundColor ?? AppColors.white,
        resizeToAvoidBottomInset: true,
        appBar: appBar,
        body: SafeArea(
          top: false,
          left: false,
          right: false,
          bottom: bottomNavigationBar == null,
          child: KeyboardDismissOnTap(child: body),
        ),
        bottomNavigationBar: bottomNavigationBar,
        floatingActionButton: floatingActionButton,
        floatingActionButtonLocation: floatingActionButtonLocation,
      ),
    );
  }
}
