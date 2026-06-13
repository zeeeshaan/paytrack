import 'package:flutter/material.dart';

/// Responsive Configuration System for ReceiptPro
/// Handles different layouts for Phone vs Tablet (iPad)

// ============================================
// 1. DEVICE TYPE ENUM
// ============================================
enum DeviceType {
  phone,
  tablet,
}

// ============================================
// 2. RESPONSIVE CONSTANTS CLASS
// ============================================
class ResponsiveConstants {
  // Device Type Detection
  static const double phoneMaxWidth = 600; // Max width for phone
  static const double tabletMinWidth = 601; // Min width for tablet
  static const double tabletMaxWidth = 1200;

  // Phone Breakpoints
  static const double smallPhoneWidth = 320;
  static const double mediumPhoneWidth = 375;
  static const double largePhoneWidth = 430;
  static const double xlPhoneWidth = 600;

  // Tablet Breakpoints
  static const double ipadMiniWidth = 768; // iPad Mini
  static const double ipadWidth = 810; // iPad (Standard)
  static const double ipadAirWidth = 820; // iPad Air
  static const double ipadProWidth = 1024; // iPad Pro 11"
  static const double ipadPro12Width = 1366; // iPad Pro 12.9"

  // Spacing Scales
  static const double spacingXSmall = 4;
  static const double spacingSmall = 8;
  static const double spacingMedium = 16;
  static const double spacingLarge = 24;
  static const double spacingXLarge = 32;
  static const double spacingXXLarge = 48;

  // Border Radius
  static const double radiusSmall = 8;
  static const double radiusMedium = 12;
  static const double radiusLarge = 16;
  static const double radiusXLarge = 24;
}

// ============================================
// 3. RESPONSIVE SIZES CLASS
// ============================================
class ResponsiveSizes {
  final BuildContext context;

  ResponsiveSizes(this.context);

  // Device Detection
  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;
  double get devicePixelRatio => MediaQuery.of(context).devicePixelRatio;

  bool get isPhone => screenWidth <= ResponsiveConstants.phoneMaxWidth;
  bool get isTablet => screenWidth > ResponsiveConstants.phoneMaxWidth;

  bool get isLandscape =>
      MediaQuery.of(context).orientation == Orientation.landscape;
  bool get isPortrait =>
      MediaQuery.of(context).orientation == Orientation.portrait;

  // Safe area
  EdgeInsets get safePadding => MediaQuery.of(context).padding;
  EdgeInsets get viewInsets => MediaQuery.of(context).viewInsets;

  // Device Type
  DeviceType get deviceType => isPhone ? DeviceType.phone : DeviceType.tablet;

  // Specific Device Detection
  bool get isSmallPhone => screenWidth <= ResponsiveConstants.smallPhoneWidth;
  bool get isMediumPhone =>
      screenWidth > ResponsiveConstants.smallPhoneWidth &&
          screenWidth <= ResponsiveConstants.mediumPhoneWidth;
  bool get isLargePhone =>
      screenWidth > ResponsiveConstants.mediumPhoneWidth &&
          screenWidth <= ResponsiveConstants.largePhoneWidth;
  bool get isXLPhone =>
      screenWidth > ResponsiveConstants.largePhoneWidth &&
          screenWidth <= ResponsiveConstants.xlPhoneWidth;

  bool get isIpadMini =>
      screenWidth >= ResponsiveConstants.ipadMiniWidth &&
          screenWidth < ResponsiveConstants.ipadWidth;
  bool get isIpadStandard =>
      screenWidth >= ResponsiveConstants.ipadWidth &&
          screenWidth < ResponsiveConstants.ipadAirWidth;
  bool get isIpadAir =>
      screenWidth >= ResponsiveConstants.ipadAirWidth &&
          screenWidth < ResponsiveConstants.ipadProWidth;
  bool get isIpadPro11 =>
      screenWidth >= ResponsiveConstants.ipadProWidth &&
          screenWidth < ResponsiveConstants.ipadPro12Width;
  bool get isIpadPro12 =>
      screenWidth >= ResponsiveConstants.ipadPro12Width;

  // Font Sizes - Responsive
  double get fontXSmall => isPhone ? 10 : 12;
  double get fontSmall => isPhone ? 12 : 14;
  double get fontRegular => isPhone ? 14 : 16;
  double get fontMedium => isPhone ? 16 : 18;
  double get fontLarge => isPhone ? 18 : 20;
  double get fontXLarge => isPhone ? 20 : 24;
  double get fontXXLarge => isPhone ? 24 : 32;
  double get fontTitleLarge => isPhone ? 28 : 36;

  // Padding/Margins - Responsive
  double get paddingXSmall => isPhone ? 4 : 6;
  double get paddingSmall => isPhone ? 8 : 12;
  double get paddingMedium => isPhone ? 16 : 20;
  double get paddingLarge => isPhone ? 24 : 32;
  double get paddingXLarge => isPhone ? 32 : 48;

  // Widget Heights - Responsive
  double get buttonHeight => isPhone ? 48 : 56;
  double get inputHeight => isPhone ? 48 : 56;
  double get cardPadding => isPhone ? 16 : 24;
  double get cardBorderRadius => isPhone ? 12 : 16;

  // Grid/List Spacing
  int get gridColumns => isPhone ? 2 : (isTablet ? 4 : 6);
  double get gridSpacing => isPhone ? 12 : 20;

  // Max width for content
  double get maxContentWidth => isPhone ? screenWidth : 1000;

  // Dynamic sizing function
  double scale(double phoneSize, {double? tabletSize}) {
    return isPhone ? phoneSize : (tabletSize ?? phoneSize * 1.25);
  }

  // Percentage-based sizing
  double widthPercent(double percent) => screenWidth * percent;
  double heightPercent(double percent) => screenHeight * percent;
}

// ============================================
// 4. RESPONSIVE PADDING HELPER
// ============================================
class ResponsivePadding extends StatelessWidget {
  final Widget child;
  final double? phonePadding;
  final double? tabletPadding;
  final EdgeInsets? phoneEdge;
  final EdgeInsets? tabletEdge;

  const ResponsivePadding({
    Key? key,
    required this.child,
    this.phonePadding,
    this.tabletPadding,
    this.phoneEdge,
    this.tabletEdge,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    if (phoneEdge != null || tabletEdge != null) {
      return Padding(
        padding: sizes.isPhone ? (phoneEdge ?? EdgeInsets.zero) : (tabletEdge ?? EdgeInsets.zero),
        child: child,
      );
    }

    final padding = sizes.isPhone ? (phonePadding ?? 16) : (tabletPadding ?? 24);
    return Padding(
      padding: EdgeInsets.all(padding),
      child: child,
    );
  }
}

// ============================================
// 5. RESPONSIVE GRID/LIST WIDGET
// ============================================
class ResponsiveGridView extends StatelessWidget {
  final List<Widget> children;
  final double phoneSpacing;
  final double tabletSpacing;
  final int? phoneColumns;
  final int? tabletColumns;

  const ResponsiveGridView({
    Key? key,
    required this.children,
    this.phoneSpacing = 12,
    this.tabletSpacing = 20,
    this.phoneColumns = 2,
    this.tabletColumns = 4,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);
    final isPhone = sizes.isPhone;
    final spacing = isPhone ? phoneSpacing : tabletSpacing;
    final columns = isPhone ? phoneColumns! : tabletColumns!;

    return GridView.count(
      crossAxisCount: columns,
      mainAxisSpacing: spacing,
      crossAxisSpacing: spacing,
      childAspectRatio: 1,
      children: children,
    );
  }
}

// ============================================
// 6. RESPONSIVE TEXT WIDGET
// ============================================
class ResponsiveText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final double? phoneSize;
  final double? tabletSize;
  final FontWeight fontWeight;
  final Color? color;
  final TextAlign textAlign;

  const ResponsiveText(
      this.text, {
        Key? key,
        this.style,
        this.phoneSize = 14,
        this.tabletSize,
        this.fontWeight = FontWeight.normal,
        this.color,
        this.textAlign = TextAlign.left,
      }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);
    final fontSize = sizes.isPhone ? phoneSize! : (tabletSize ?? phoneSize! * 1.2);

    return Text(
      text,
      style: style ??
          TextStyle(
            fontSize: fontSize,
            fontWeight: fontWeight,
            color: color,
          ),
      textAlign: textAlign,
    );
  }
}

// ============================================
// 7. RESPONSIVE BUTTON WIDGET
// ============================================
class ResponsiveButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final Color textColor;
  final double? width;
  final double? height;

  const ResponsiveButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.backgroundColor = const Color(0xFF1E40AF),
    this.textColor = const Color(0xFFFFFFFF),
    this.width,
    this.height,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);
    final buttonWidth = width ?? (sizes.isPhone ? sizes.screenWidth * 0.85 : 400);
    final buttonHeight = height ?? sizes.buttonHeight;

    return SizedBox(
      width: buttonWidth,
      height: buttonHeight,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: TextStyle(
            fontSize: sizes.isPhone ? 16 : 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

// ============================================
// 8. RESPONSIVE CARD WIDGET
// ============================================
class ResponsiveCard extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;
  final EdgeInsets? padding;
  final double? borderRadius;

  const ResponsiveCard({
    Key? key,
    required this.child,
    this.backgroundColor,
    this.padding,
    this.borderRadius,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Card(
      color: backgroundColor ?? const Color(0xFF1A1F35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? sizes.cardBorderRadius),
      ),
      child: Padding(
        padding: padding ?? EdgeInsets.all(sizes.cardPadding),
        child: child,
      ),
    );
  }
}

// ============================================
// 9. RESPONSIVE CONTAINER (Main Layout Helper)
// ============================================
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final bool centerContent;
  final EdgeInsets? padding;

  const ResponsiveContainer({
    Key? key,
    required this.child,
    this.centerContent = false,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    Widget content = child;

    if (sizes.isTablet) {
      // For tablet: Center content with max width
      content = Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: sizes.maxContentWidth),
          child: child,
        ),
      );
    }

    return Padding(
      padding: padding ??
          EdgeInsets.all(
            sizes.isPhone ? sizes.paddingMedium : sizes.paddingLarge,
          ),
      child: content,
    );
  }
}

// ============================================
// 10. RESPONSIVE LAYOUT BUILDER
// ============================================
class ResponsiveLayout extends StatelessWidget {
  final Widget phoneLayout;
  final Widget tabletLayout;
  final Widget? landscapeLayout;

  const ResponsiveLayout({
    Key? key,
    required this.phoneLayout,
    required this.tabletLayout,
    this.landscapeLayout,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    // Return landscape layout if specified and in landscape
    if (landscapeLayout != null && sizes.isLandscape) {
      return landscapeLayout!;
    }

    // Return tablet or phone layout
    return sizes.isTablet ? tabletLayout : phoneLayout;
  }
}

