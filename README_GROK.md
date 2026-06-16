# PayTrack Handoff README

This file is a handoff document for continuing work on the PayTrack Flutter app.

It intentionally includes the shared/non-screen project code and excludes feature screen implementations for:

- Authentication screens and widgets
- Splash screen and widgets
- Login screen
- Signup screen
- Forgot password screen
- Business setup screen and widgets

Those excluded folders exist in `lib/features/`, but their code is not pasted here by request.

## Project Summary

PayTrack is a Flutter app for payment/business tracking. The current app is using a dark theme by default and currently opens the business setup screen from `main.dart`.

Current app setup:

- App name: `PayTrack`
- Flutter SDK constraint: `^3.12.1`
- Main dependencies: `responsive_builder`, `flutter_animate`, `image_picker`
- Launcher icons generated with `flutter_launcher_icons`
- Main logo asset: `assets/images/paytrack_app_logo.png`
- iOS/macOS image picker permissions have been added to `Info.plist`

## Current Folder Shape

```text
lib/
  main.dart
  core/
    constants/
      app_assets.dart
      app_color.dart
      app_strings.dart
      app_text.dart
    error/
      app_exception.dart
      error_handler.dart
      failure.dart
    helper/
      image_picker.dart
    responsive/
      app_responsive.dart
  shared/
    app_widgets/
      app_button.dart
      app_toast.dart
      loader.dart
      textfield.dart
  features/
    authentication/        # excluded from this handoff code section
    splash_screen/         # excluded from this handoff code section
    business_setup/        # excluded from this handoff code section
```

## Notes For Next Developer

- Preserve the existing `core` and `shared` pattern for reusable code.
- Use `AppColors` for colors and themes.
- Use `ResponsiveSizes` and responsive widgets from `app_responsive.dart` for phone/tablet layout work.
- Use `AppButton`, `AppTextField`, `AppLoader`, and `AppToast` from `lib/shared/app_widgets` instead of creating duplicate UI widgets.
- Use `AppConstants.appLogo` for the app logo image.
- If changing the startup flow, update `home:` in `lib/main.dart`.
- The image picker helper currently has a dialog flow that may need cleanup before production use. The camera/gallery button handlers pop the dialog and then pop again with the selected file.
- Some assets referenced in `AppConstants` may not match the actual files exactly yet. Current actual logo is `assets/images/paytrack_app_logo.png`.

## Commands

```sh
flutter pub get
flutter analyze
dart format lib
dart run flutter_launcher_icons
```

## Important Config

### `pubspec.yaml`

```yaml
name: paytrack
description: "A new Flutter project."
publish_to: 'none'

version: 1.0.0+1

environment:
  sdk: ^3.12.1

dependencies:
  flutter:
    sdk: flutter

  cupertino_icons: ^1.0.8
  responsive_builder:
  flutter_animate:
  image_picker:

dev_dependencies:
  flutter_test:
    sdk: flutter

  flutter_lints: ^6.0.0
  flutter_launcher_icons: ^0.14.4

flutter_launcher_icons:
  android: true
  ios: true
  image_path: assets/images/paytrack_app_logo.png
  adaptive_icon_background: assets/images/paytrack_app_logo.png
  adaptive_icon_foreground: assets/images/paytrack_app_logo.png
  remove_alpha_ios: true

flutter:
  uses-material-design: true

  assets:
    - assets/images/
    - assets/icons/
```

### iOS Image Picker Permissions

`ios/Runner/Info.plist` contains:

```xml
<key>CFBundleDisplayName</key>
<string>PayTrack</string>
<key>CFBundleName</key>
<string>PayTrack</string>
<key>NSCameraUsageDescription</key>
<string>PayTrack needs camera access to let you take photos.</string>
<key>NSMicrophoneUsageDescription</key>
<string>PayTrack needs microphone access when recording videos.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>PayTrack needs photo library access to let you choose images.</string>
```

### macOS Image Picker Permissions

`macos/Runner/Info.plist` contains:

```xml
<key>CFBundleDisplayName</key>
<string>PayTrack</string>
<key>CFBundleName</key>
<string>PayTrack</string>
<key>NSCameraUsageDescription</key>
<string>PayTrack needs camera access to let you take photos.</string>
<key>NSMicrophoneUsageDescription</key>
<string>PayTrack needs microphone access when recording videos.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>PayTrack needs photo library access to let you choose images.</string>
```

## Included Code

### `lib/main.dart`

```dart
import 'package:flutter/material.dart';
import 'package:paytrack/features/business_setup/presentation/page/business_setup.dart';
import 'core/constants/app_color.dart';
import 'features/splash_screen/presentation/page/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PayTrack',
      debugShowCheckedModeBanner: false,
      theme: AppColors.lightTheme,
      darkTheme: AppColors.darkTheme,
      themeMode: ThemeMode.dark,
      home: const BusinessSetupScreen(),
    );
  }
}
```

### `lib/core/constants/app_assets.dart`

```dart
class AppConstants {
  // Asset Paths - Images
  static const String assetPath = 'assets/images';
  static const String iconPath = 'assets/icons';
  static const String lottie = 'assets/lottie';

  // App Logo
  static const String appLogo = 'assets/images/paytrack_app_logo.png';

  // Social Login Assets
  static const String googleIcon = '$assetPath/googlelogo.png';
  static const String appleIcon = '$assetPath/applelogo.png';
  static const String googleLogo = '$iconPath/googlelogo.svg';
  static const String appleLogo = '$iconPath/applelogo.svg';

  // Getters
  static num get minPasswordLength => 6;

  static String get emailRegex =>
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
}
```

### `lib/core/constants/app_color.dart`

```dart
import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF1E40AF);
  static const Color primaryDark = Color(0xFF1A1F35);
  static const Color primaryDarkest = Color(0xFF0F172A);

  static const Color emeraldGreen = Color(0xFF059669);
  static const Color amberGold = Color(0xFFF59E0B);

  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGray = Color(0xFFF9FAFB);
  static const Color mediumGray = Color(0xFFE5E7EB);
  static const Color darkGray = Color(0xFF6B7280);
  static const Color darkText = Color(0xFF111827);

  static const Color success = Color(0xFF059669);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF1E40AF);

  static const List<Color> splashGradient = [
    Color(0xFF1E40AF),
    Color(0xFF059669),
  ];

  static const List<Color> darkGradient = [
    Color(0xFF0F172A),
    Color(0xFF1A1F35),
  ];

  static const Color cardBgDark = Color(0xFF1A1F35);
  static const Color cardBgLight = Color(0xFFFFFFFF);
  static const Color inputBorder = Color(0xFFE5E7EB);
  static const Color inputFocusBorder = Color(0xFF1E40AF);
  static const Color inputErrorBorder = Color(0xFFDC2626);
  static const Color textFieldPlaceholder = Color(0xFF9CA3AF);

  static const Color currencyUSD = Color(0xFF1E40AF);
  static const Color currencyEUR = Color(0xFF059669);
  static const Color currencyGBP = Color(0xFFF59E0B);
  static const Color currencyPKR = Color(0xFF8B5CF6);
  static const Color currencyCAD = Color(0xFFEF4444);
  static const Color currencyAUD = Color(0xFF06B6D4);
  static const Color currencyINR = Color(0xFFF97316);
  static const Color currencyJPY = Color(0xFFEC4899);

  static const Color shadow = Color(0x1F000000);
  static const Color overlayDark = Color(0x80000000);
  static const Color overlayLight = Color(0x80FFFFFF);

  static const Color googleBg = Color(0xFFFAFAFA);
  static const Color appleBg = Color(0xFF000000);

  static Color getCurrencyColor(String currencyCode) {
    switch (currencyCode.toUpperCase()) {
      case 'USD':
        return currencyUSD;
      case 'EUR':
        return currencyEUR;
      case 'GBP':
        return currencyGBP;
      case 'PKR':
        return currencyPKR;
      case 'CAD':
        return currencyCAD;
      case 'AUD':
        return currencyAUD;
      case 'INR':
        return currencyINR;
      case 'JPY':
        return currencyJPY;
      default:
        return primaryBlue;
    }
  }

  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
      case 'received':
        return success;
      case 'pending':
      case 'awaiting':
        return warning;
      case 'overdue':
      case 'failed':
        return error;
      default:
        return info;
    }
  }

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: primaryBlue,
    scaffoldBackgroundColor: lightGray,
    appBarTheme: const AppBarTheme(
      backgroundColor: white,
      foregroundColor: darkText,
      elevation: 0,
      centerTitle: true,
    ),
    buttonTheme: const ButtonThemeData(
      buttonColor: primaryBlue,
      textTheme: ButtonTextTheme.primary,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryBlue,
        foregroundColor: white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: inputBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: inputBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: primaryBlue, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: error),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: primaryBlue,
    scaffoldBackgroundColor: primaryDarkest,
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryDark,
      foregroundColor: white,
      elevation: 0,
      centerTitle: true,
    ),
    buttonTheme: const ButtonThemeData(
      buttonColor: primaryBlue,
      textTheme: ButtonTextTheme.primary,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryBlue,
        foregroundColor: white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cardBgDark,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: darkGray),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: darkGray),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: primaryBlue, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: error),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
  );
}

extension ColorExtension on Color {
  Color withOpacityValue(double opacity) {
    return withOpacity(opacity);
  }

  Color getContrastingTextColor() {
    final luminance = computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}
```

### `lib/core/constants/app_strings.dart`

```dart
class AppStrings {
  static const String appName = 'PayTrack';
  static const String tagline = 'PAYMENTS, PERFECTED';

  static const String paymentsText = 'PAYMENTS, PERFECTED';

  static const String welcomeBack = 'Welcome Back';
  static const String signInSubtitle = 'Sign in to your account to continue';
  static const String emailLabel = 'Email Address';
  static const String emailHint = 'Enter your email';
  static const String passwordLabel = 'Password';
  static const String passwordHint = 'Enter password';
  static const String forgotPassword = 'Forgot password?';
  static const String signInButton = 'Sign In';
  static const String orText = 'OR';
  static const String continueWithGoogle = 'Continue with Google';
  static const String continueWithApple = 'Continue with Apple';
  static const String signUpText = 'Sign Up';
  static const String dontHaveAccount = 'Don\'t have an account? ';

  static const String emailRequired = 'Email is required';
  static const String emailInvalid = 'Please enter a valid email';
  static const String passwordRequired = 'Password is required';
  static const String passwordMinLength = 'Password must be at least 6 characters';

  static const String loginFailed = 'Login failed. Please try again.';
  static const String networkError = 'Network error. Please check your connection.';
  static const String unknownError = 'An unknown error occurred.';

  static const String loginSuccess = 'Login successful!';
  static const String logoutSuccess = 'Logged out successfully!';

  static const String signInButtonText = 'Sign In';
  static const String cancelButton = 'Cancel';
  static const String retryButton = 'Retry';

  static const String loading = 'Loading...';
  static const String loggingIn = 'Logging in...';

  static const String loginRoute = '/login';
  static const String homeRoute = '/home';
  static const String splashRoute = '/splash';
  static const String signUpRoute = '/signup';
  static const String forgotPasswordRoute = '/forgot-password';
}
```

### `lib/core/constants/app_text.dart`

```dart
import 'package:flutter/material.dart';

class AppTextStyles {
  AppTextStyles._();

  static const TextStyle heading = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle title = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle body = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
  );

  static const TextStyle small = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
  );
}

class AppText extends StatelessWidget {
  const AppText(
    this.text, {
    super.key,
    this.color,
    this.fontSize = 16,
    this.fontWeight = FontWeight.normal,
    this.textAlign,
    this.maxLines,
  });

  const AppText.heading(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
  })  : fontSize = 24,
        fontWeight = FontWeight.bold;

  const AppText.title(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
  })  : fontSize = 20,
        fontWeight = FontWeight.w600;

  const AppText.body(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
  })  : fontSize = 16,
        fontWeight = FontWeight.normal;

  const AppText.small(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
  })  : fontSize = 12,
        fontWeight = FontWeight.normal;

  final String text;
  final Color? color;
  final double fontSize;
  final FontWeight fontWeight;
  final TextAlign? textAlign;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      style: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
      ),
    );
  }
}
```

### `lib/core/helper/image_picker.dart`

```dart
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImagePickerHelper {
  static final ImagePicker _imagePicker = ImagePicker();

  static Future<File?> pickImageFromGallery() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        return File(pickedFile.path);
      }
      return null;
    } catch (e) {
      print('Error picking image from gallery: $e');
      return null;
    }
  }

  static Future<File?> pickImageFromCamera() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        return File(pickedFile.path);
      }
      return null;
    } catch (e) {
      print('Error picking image from camera: $e');
      return null;
    }
  }

  static Future<File?> pickImageWithOptions(
    BuildContext context,
  ) async {
    return showDialog<File?>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Select Image'),
          content: const Text('Choose image source'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final file = await pickImageFromCamera();
                Navigator.of(context).pop(file);
              },
              child: const Text('Camera'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final file = await pickImageFromGallery();
                Navigator.of(context).pop(file);
              },
              child: const Text('Gallery'),
            ),
          ],
        );
      },
    );
  }

  static bool isValidImageFile(File? file) {
    if (file == null) return false;
    final validExtensions = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
    final extension = file.path.split('.').last.toLowerCase();
    return validExtensions.contains(extension);
  }

  static double getFileSizeInMB(File file) {
    int sizeInBytes = file.lengthSync();
    double sizeInMB = sizeInBytes / (1024 * 1024);
    return sizeInMB;
  }

  static bool isValidFileSize(File? file, {double maxSizeMB = 5.0}) {
    if (file == null) return false;
    double sizeInMB = getFileSizeInMB(file);
    return sizeInMB <= maxSizeMB;
  }
}
```

### `lib/core/responsive/app_responsive.dart`

```dart
import 'package:flutter/material.dart';

enum DeviceType {
  phone,
  tablet,
}

class ResponsiveConstants {
  static const double phoneMaxWidth = 600;
  static const double tabletMinWidth = 601;
  static const double tabletMaxWidth = 1200;

  static const double smallPhoneWidth = 320;
  static const double mediumPhoneWidth = 375;
  static const double largePhoneWidth = 430;
  static const double xlPhoneWidth = 600;

  static const double ipadMiniWidth = 768;
  static const double ipadWidth = 810;
  static const double ipadAirWidth = 820;
  static const double ipadProWidth = 1024;
  static const double ipadPro12Width = 1366;

  static const double spacingXSmall = 4;
  static const double spacingSmall = 8;
  static const double spacingMedium = 16;
  static const double spacingLarge = 24;
  static const double spacingXLarge = 32;
  static const double spacingXXLarge = 48;

  static const double radiusSmall = 8;
  static const double radiusMedium = 12;
  static const double radiusLarge = 16;
  static const double radiusXLarge = 24;
}

class ResponsiveSizes {
  final BuildContext context;

  ResponsiveSizes(this.context);

  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;
  double get devicePixelRatio => MediaQuery.of(context).devicePixelRatio;

  bool get isPhone => screenWidth <= ResponsiveConstants.phoneMaxWidth;
  bool get isTablet => screenWidth > ResponsiveConstants.phoneMaxWidth;

  bool get isLandscape =>
      MediaQuery.of(context).orientation == Orientation.landscape;
  bool get isPortrait =>
      MediaQuery.of(context).orientation == Orientation.portrait;

  EdgeInsets get safePadding => MediaQuery.of(context).padding;
  EdgeInsets get viewInsets => MediaQuery.of(context).viewInsets;

  DeviceType get deviceType => isPhone ? DeviceType.phone : DeviceType.tablet;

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
  bool get isIpadPro12 => screenWidth >= ResponsiveConstants.ipadPro12Width;

  double get fontXSmall => isPhone ? 10 : 12;
  double get fontSmall => isPhone ? 12 : 14;
  double get fontRegular => isPhone ? 14 : 16;
  double get fontMedium => isPhone ? 16 : 18;
  double get fontLarge => isPhone ? 18 : 20;
  double get fontXLarge => isPhone ? 20 : 24;
  double get fontXXLarge => isPhone ? 24 : 32;
  double get fontTitleLarge => isPhone ? 28 : 36;

  double get paddingXSmall => isPhone ? 4 : 6;
  double get paddingSmall => isPhone ? 8 : 12;
  double get paddingMedium => isPhone ? 16 : 20;
  double get paddingLarge => isPhone ? 24 : 32;
  double get paddingXLarge => isPhone ? 32 : 48;

  double get buttonHeight => isPhone ? 48 : 56;
  double get inputHeight => isPhone ? 48 : 56;
  double get cardPadding => isPhone ? 16 : 24;
  double get cardBorderRadius => isPhone ? 12 : 16;

  int get gridColumns => isPhone ? 2 : (isTablet ? 4 : 6);
  double get gridSpacing => isPhone ? 12 : 20;

  double get maxContentWidth => isPhone ? screenWidth : 1000;

  double scale(double phoneSize, {double? tabletSize}) {
    return isPhone ? phoneSize : (tabletSize ?? phoneSize * 1.25);
  }

  double widthPercent(double percent) => screenWidth * percent;
  double heightPercent(double percent) => screenHeight * percent;
}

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
        padding:
            sizes.isPhone ? (phoneEdge ?? EdgeInsets.zero) : (tabletEdge ?? EdgeInsets.zero),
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

    if (landscapeLayout != null && sizes.isLandscape) {
      return landscapeLayout!;
    }

    return sizes.isTablet ? tabletLayout : phoneLayout;
  }
}
```

### `lib/core/error/app_exception.dart`

```dart
class AppException implements Exception {
  const AppException({
    required this.message,
    this.code,
    this.details,
    this.stackTrace,
    this.type = AppExceptionType.unknown,
  });

  final String message;
  final String? code;
  final Object? details;
  final StackTrace? stackTrace;
  final AppExceptionType type;

  factory AppException.network({
    String message = 'No internet connection. Please check your network.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.network,
    );
  }

  factory AppException.timeout({
    String message = 'Request timed out. Please try again.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.timeout,
    );
  }

  factory AppException.auth({
    String message = 'Authentication failed. Please login again.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.auth,
    );
  }

  factory AppException.permission({
    String message = 'You do not have permission to perform this action.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.permission,
    );
  }

  factory AppException.validation({
    String message = 'Invalid data. Please check and try again.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.validation,
    );
  }

  factory AppException.notFound({
    String message = 'Requested data was not found.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.notFound,
    );
  }

  factory AppException.server({
    String message = 'Server error. Please try again later.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.server,
    );
  }

  factory AppException.database({
    String message = 'Database error. Please try again.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.database,
    );
  }

  factory AppException.storage({
    String message = 'File storage error. Please try again.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.storage,
    );
  }

  factory AppException.parsing({
    String message = 'Data format error. Please try again.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.parsing,
    );
  }

  factory AppException.unknown({
    String message = 'Something went wrong. Please try again.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.unknown,
    );
  }

  @override
  String toString() {
    return 'AppException(type: $type, code: $code, message: $message)';
  }
}

enum AppExceptionType {
  network,
  timeout,
  auth,
  permission,
  validation,
  notFound,
  server,
  database,
  storage,
  parsing,
  unknown,
}
```

### `lib/core/error/error_handler.dart`

```dart
import 'dart:async';
import 'dart:io';

import 'app_exception.dart';
import 'failure.dart';

class ErrorHandler {
  const ErrorHandler._();

  static Failure handle(Object error, [StackTrace? stackTrace]) {
    if (error is Failure) {
      return error;
    }

    if (error is AppException) {
      return Failure.fromException(error);
    }

    final exception = toException(error, stackTrace);
    return Failure.fromException(exception);
  }

  static AppException toException(Object error, [StackTrace? stackTrace]) {
    if (error is AppException) {
      return error;
    }

    if (error is SocketException) {
      return AppException.network(
        message: 'No internet connection. Please check your network.',
        details: error,
        stackTrace: stackTrace,
      );
    }

    if (error is TimeoutException) {
      return AppException.timeout(
        message: 'Request timed out. Please try again.',
        details: error,
        stackTrace: stackTrace,
      );
    }

    if (error is FormatException) {
      return AppException.parsing(
        message: 'Invalid data format received.',
        details: error,
        stackTrace: stackTrace,
      );
    }

    if (error is ArgumentError) {
      return AppException.validation(
        message: error.message?.toString() ?? 'Invalid input provided.',
        details: error,
        stackTrace: stackTrace,
      );
    }

    final runtimeType = error.runtimeType.toString().toLowerCase();
    final message = _extractMessage(error);

    if (runtimeType.contains('authexception')) {
      return AppException.auth(
        message: message ?? 'Authentication failed. Please login again.',
        code: _extractCode(error),
        details: error,
        stackTrace: stackTrace,
      );
    }

    if (runtimeType.contains('postgrestexception')) {
      return AppException.database(
        message: message ?? 'Database error. Please try again.',
        code: _extractCode(error),
        details: error,
        stackTrace: stackTrace,
      );
    }

    if (runtimeType.contains('storageexception')) {
      return AppException.storage(
        message: message ?? 'File storage error. Please try again.',
        code: _extractCode(error),
        details: error,
        stackTrace: stackTrace,
      );
    }

    if (runtimeType.contains('functionsexception')) {
      return AppException.server(
        message: message ?? 'Server function error. Please try again.',
        code: _extractCode(error),
        details: error,
        stackTrace: stackTrace,
      );
    }

    return AppException.unknown(
      message: message ?? 'Something went wrong. Please try again.',
      details: error,
      stackTrace: stackTrace,
    );
  }

  static String message(Object error) {
    return handle(error).message;
  }

  static String? _extractMessage(Object error) {
    try {
      final dynamic dynamicError = error;
      final dynamic value = dynamicError.message;

      if (value == null) return null;

      final message = value.toString().trim();

      if (message.isEmpty) return null;

      return message;
    } catch (_) {
      final text = error.toString().trim();

      if (text.isEmpty) return null;

      if (text.startsWith('Exception: ')) {
        return text.replaceFirst('Exception: ', '');
      }

      return text;
    }
  }

  static String? _extractCode(Object error) {
    try {
      final dynamic dynamicError = error;
      final dynamic value = dynamicError.code;

      if (value == null) return null;

      final code = value.toString().trim();

      if (code.isEmpty) return null;

      return code;
    } catch (_) {
      return null;
    }
  }
}
```

### `lib/core/error/failure.dart`

```dart
import 'app_exception.dart';

class Failure {
  const Failure({
    required this.message,
    this.code,
    this.details,
    this.type = FailureType.unknown,
  });

  final String message;
  final String? code;
  final Object? details;
  final FailureType type;

  factory Failure.fromException(AppException exception) {
    return Failure(
      message: exception.message,
      code: exception.code,
      details: exception.details,
      type: _mapExceptionType(exception.type),
    );
  }

  factory Failure.network({
    String message = 'No internet connection. Please check your network.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.network,
    );
  }

  factory Failure.timeout({
    String message = 'Request timed out. Please try again.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.timeout,
    );
  }

  factory Failure.auth({
    String message = 'Authentication failed. Please login again.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.auth,
    );
  }

  factory Failure.permission({
    String message = 'You do not have permission to perform this action.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.permission,
    );
  }

  factory Failure.validation({
    String message = 'Invalid data. Please check and try again.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.validation,
    );
  }

  factory Failure.notFound({
    String message = 'Requested data was not found.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.notFound,
    );
  }

  factory Failure.server({
    String message = 'Server error. Please try again later.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.server,
    );
  }

  factory Failure.database({
    String message = 'Database error. Please try again.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.database,
    );
  }

  factory Failure.storage({
    String message = 'File storage error. Please try again.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.storage,
    );
  }

  factory Failure.parsing({
    String message = 'Data format error. Please try again.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.parsing,
    );
  }

  factory Failure.unknown({
    String message = 'Something went wrong. Please try again.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.unknown,
    );
  }

  bool get isNetwork => type == FailureType.network;
  bool get isAuth => type == FailureType.auth;
  bool get isPermission => type == FailureType.permission;
  bool get isValidation => type == FailureType.validation;
  bool get isServer => type == FailureType.server;

  static FailureType _mapExceptionType(AppExceptionType type) {
    switch (type) {
      case AppExceptionType.network:
        return FailureType.network;
      case AppExceptionType.timeout:
        return FailureType.timeout;
      case AppExceptionType.auth:
        return FailureType.auth;
      case AppExceptionType.permission:
        return FailureType.permission;
      case AppExceptionType.validation:
        return FailureType.validation;
      case AppExceptionType.notFound:
        return FailureType.notFound;
      case AppExceptionType.server:
        return FailureType.server;
      case AppExceptionType.database:
        return FailureType.database;
      case AppExceptionType.storage:
        return FailureType.storage;
      case AppExceptionType.parsing:
        return FailureType.parsing;
      case AppExceptionType.unknown:
        return FailureType.unknown;
    }
  }

  @override
  String toString() {
    return 'Failure(type: $type, code: $code, message: $message)';
  }
}

enum FailureType {
  network,
  timeout,
  auth,
  permission,
  validation,
  notFound,
  server,
  database,
  storage,
  parsing,
  unknown,
}
```

## Shared Widgets Included

The following files are part of the reusable UI layer:

- `lib/shared/app_widgets/app_button.dart`
- `lib/shared/app_widgets/app_toast.dart`
- `lib/shared/app_widgets/loader.dart`
- `lib/shared/app_widgets/textfield.dart`

When continuing the app, prefer using these shared widgets before adding feature-specific duplicates.

### `lib/shared/app_widgets/app_button.dart`

```dart
import 'package:flutter/material.dart';

import '../../core/constants/app_color.dart';
import '../../core/responsive/app_responsive.dart';

enum ButtonType {
  primary,
  secondary,
  success,
  danger,
  outline,
  ghost,
}

enum ButtonSize {
  small,
  medium,
  large,
}

class AppButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonType type;
  final ButtonSize size;
  final bool isLoading;
  final bool isEnabled;
  final double? width;
  final double? height;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final EdgeInsets? padding;
  final double? borderRadius;
  final Color? customBackgroundColor;
  final Color? customTextColor;
  final double? customFontSize;

  const AppButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.type = ButtonType.primary,
    this.size = ButtonSize.large,
    this.isLoading = false,
    this.isEnabled = true,
    this.width,
    this.height,
    this.prefixIcon,
    this.suffixIcon,
    this.padding,
    this.borderRadius,
    this.customBackgroundColor,
    this.customTextColor,
    this.customFontSize,
  }) : super(key: key);

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 200),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onButtonPressed() {
    if (!widget.isLoading && widget.isEnabled) {
      _animationController.forward().then((_) {
        _animationController.reverse();
      });
      widget.onPressed?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    Color backgroundColor = _getBackgroundColor();
    Color textColor = _getTextColor();
    double fontSize = widget.customFontSize ?? _getFontSize(sizes);
    double buttonHeight = widget.height ?? _getHeight(sizes);
    double buttonWidth = widget.width ??
        (sizes.isPhone ? sizes.screenWidth * 0.9 : double.infinity);

    return ScaleTransition(
      scale: Tween<double>(begin: 1.0, end: 0.95).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
      ),
      child: SizedBox(
        width: buttonWidth,
        height: buttonHeight,
        child: _buildButtonChild(
          backgroundColor,
          textColor,
          fontSize,
          sizes,
        ),
      ),
    );
  }

  Widget _buildButtonChild(
    Color backgroundColor,
    Color textColor,
    double fontSize,
    ResponsiveSizes sizes,
  ) {
    if (widget.type == ButtonType.outline || widget.type == ButtonType.ghost) {
      return OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: widget.type == ButtonType.ghost
              ? Colors.transparent
              : backgroundColor,
          side: BorderSide(
            color: backgroundColor,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              widget.borderRadius ?? 12,
            ),
          ),
          padding: widget.padding ?? EdgeInsets.zero,
        ),
        onPressed:
            widget.isEnabled && !widget.isLoading ? _onButtonPressed : null,
        child: _buildButtonContent(textColor, fontSize, sizes),
      );
    }

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor:
            widget.isEnabled ? backgroundColor : backgroundColor.withOpacity(0.5),
        foregroundColor: textColor,
        disabledBackgroundColor: backgroundColor.withOpacity(0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            widget.borderRadius ?? 12,
          ),
        ),
        padding: widget.padding ?? EdgeInsets.zero,
        elevation: 0,
      ),
      onPressed:
          widget.isEnabled && !widget.isLoading ? _onButtonPressed : null,
      child: _buildButtonContent(textColor, fontSize, sizes),
    );
  }

  Widget _buildButtonContent(
    Color textColor,
    double fontSize,
    ResponsiveSizes sizes,
  ) {
    if (widget.isLoading) {
      return SizedBox(
        width: sizes.fontLarge,
        height: sizes.fontLarge,
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(textColor),
          strokeWidth: 2,
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.prefixIcon != null) ...[
          widget.prefixIcon!,
          SizedBox(width: sizes.paddingSmall),
        ],
        Text(
          widget.text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (widget.suffixIcon != null) ...[
          SizedBox(width: sizes.paddingSmall),
          widget.suffixIcon!,
        ],
      ],
    );
  }

  Color _getBackgroundColor() {
    if (widget.customBackgroundColor != null) {
      return widget.customBackgroundColor!;
    }

    switch (widget.type) {
      case ButtonType.primary:
        return AppColors.primaryBlue;
      case ButtonType.secondary:
        return AppColors.amberGold;
      case ButtonType.success:
        return AppColors.emeraldGreen;
      case ButtonType.danger:
        return AppColors.error;
      case ButtonType.outline:
        return Colors.transparent;
      case ButtonType.ghost:
        return Colors.transparent;
    }
  }

  Color _getTextColor() {
    if (widget.customTextColor != null) {
      return widget.customTextColor!;
    }

    switch (widget.type) {
      case ButtonType.primary:
      case ButtonType.secondary:
      case ButtonType.success:
      case ButtonType.danger:
        return AppColors.white;
      case ButtonType.outline:
        return _getBackgroundColor();
      case ButtonType.ghost:
        return AppColors.darkText;
    }
  }

  double _getFontSize(ResponsiveSizes sizes) {
    switch (widget.size) {
      case ButtonSize.small:
        return sizes.fontSmall;
      case ButtonSize.medium:
        return sizes.fontRegular;
      case ButtonSize.large:
        return sizes.fontMedium;
    }
  }

  double _getHeight(ResponsiveSizes sizes) {
    switch (widget.size) {
      case ButtonSize.small:
        return sizes.scale(40, tabletSize: 44);
      case ButtonSize.medium:
        return sizes.scale(44, tabletSize: 48);
      case ButtonSize.large:
        return sizes.scale(48, tabletSize: 56);
    }
  }
}

class AppIconButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final double? size;
  final Color? backgroundColor;
  final Color? iconColor;
  final double? borderRadius;

  const AppIconButton({
    Key? key,
    required this.onPressed,
    required this.icon,
    this.size,
    this.backgroundColor,
    this.iconColor,
    this.borderRadius,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Container(
      width: size ?? sizes.scale(48, tabletSize: 56),
      height: size ?? sizes.scale(48, tabletSize: 56),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.primaryBlue,
        borderRadius: BorderRadius.circular(borderRadius ?? 12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(borderRadius ?? 12),
          child: Center(
            child: Icon(
              icon,
              color: iconColor ?? AppColors.white,
              size: sizes.fontLarge,
            ),
          ),
        ),
      ),
    );
  }
}
```

### `lib/shared/app_widgets/textfield.dart`

```dart
import 'package:flutter/material.dart';
import '../../core/constants/app_color.dart';
import '../../core/responsive/app_responsive.dart';

class AppTextField extends StatefulWidget {
  final String label;
  final String hintText;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final bool obscureText;
  final bool isRequired;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final int maxLines;
  final int minLines;
  final TextInputAction textInputAction;
  final VoidCallback? onSuffixTapped;
  final bool showErrorBorder;
  final String? errorText;
  final Color? fillColor;
  final Color? labelColor;
  final Color? borderColor;
  final double? borderRadius;

  const AppTextField({
    Key? key,
    required this.label,
    required this.hintText,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.isRequired = false,
    this.validator,
    this.onChanged,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.minLines = 1,
    this.textInputAction = TextInputAction.next,
    this.onSuffixTapped,
    this.showErrorBorder = false,
    this.errorText,
    this.fillColor,
    this.labelColor,
    this.borderColor,
    this.borderRadius,
  }) : super(key: key);

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: widget.label,
                style: TextStyle(
                  fontSize: sizes.fontSmall,
                  fontWeight: FontWeight.w600,
                  color: widget.labelColor ?? AppColors.darkText,
                ),
              ),
              if (widget.isRequired)
                TextSpan(
                  text: ' *',
                  style: TextStyle(
                    fontSize: sizes.fontSmall,
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: sizes.paddingSmall),
        TextField(
          controller: widget.controller,
          focusNode: _focusNode,
          keyboardType: widget.keyboardType,
          obscureText: widget.obscureText,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          minLines: widget.minLines,
          textInputAction: widget.textInputAction,
          onChanged: widget.onChanged,
          style: TextStyle(
            fontSize: sizes.fontRegular,
            color: AppColors.darkText,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: TextStyle(
              fontSize: sizes.fontRegular,
              color: AppColors.darkGray,
            ),
            filled: true,
            fillColor: widget.fillColor ?? AppColors.white,
            prefixIcon: widget.prefixIcon,
            suffixIcon: widget.suffixIcon != null
                ? GestureDetector(
                    onTap: widget.onSuffixTapped,
                    child: widget.suffixIcon,
                  )
                : null,
            contentPadding: EdgeInsets.symmetric(
              horizontal: sizes.paddingMedium,
              vertical: sizes.paddingMedium,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                widget.borderRadius ?? 8,
              ),
              borderSide: BorderSide(
                color: widget.borderColor ?? AppColors.inputBorder,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                widget.borderRadius ?? 8,
              ),
              borderSide: BorderSide(
                color: widget.showErrorBorder
                    ? AppColors.error
                    : (widget.borderColor ?? AppColors.inputBorder),
                width: widget.showErrorBorder ? 1.5 : 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                widget.borderRadius ?? 8,
              ),
              borderSide: BorderSide(
                color: widget.showErrorBorder
                    ? AppColors.error
                    : AppColors.inputFocusBorder,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                widget.borderRadius ?? 8,
              ),
              borderSide: BorderSide(
                color: AppColors.error,
                width: 1.5,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                widget.borderRadius ?? 8,
              ),
              borderSide: BorderSide(
                color: AppColors.error,
                width: 2,
              ),
            ),
          ),
        ),
        if (widget.errorText != null && widget.errorText!.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: sizes.paddingSmall),
            child: Text(
              widget.errorText!,
              style: TextStyle(
                fontSize: sizes.fontXSmall,
                color: AppColors.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}

class AppTextFieldPassword extends StatefulWidget {
  final String label;
  final String hintText;
  final TextEditingController? controller;
  final bool isRequired;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final Color? fillColor;
  final Color? labelColor;
  final Color? borderColor;

  const AppTextFieldPassword({
    Key? key,
    required this.label,
    required this.hintText,
    this.controller,
    this.isRequired = false,
    this.validator,
    this.onChanged,
    this.fillColor,
    this.labelColor,
    this.borderColor,
  }) : super(key: key);

  @override
  State<AppTextFieldPassword> createState() => _AppTextFieldPasswordState();
}

class _AppTextFieldPasswordState extends State<AppTextFieldPassword> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return AppTextField(
      label: widget.label,
      hintText: widget.hintText,
      controller: widget.controller,
      obscureText: _obscureText,
      isRequired: widget.isRequired,
      onChanged: widget.onChanged,
      fillColor: widget.fillColor,
      labelColor: widget.labelColor,
      borderColor: widget.borderColor,
      suffixIcon: GestureDetector(
        onTap: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
        child: Icon(
          _obscureText ? Icons.visibility_off : Icons.visibility,
          color: AppColors.darkGray,
          size: sizes.fontLarge,
        ),
      ),
    );
  }
}
```

### `lib/shared/app_widgets/loader.dart`

```dart
import 'package:flutter/material.dart';
import '../../core/constants/app_color.dart';
import '../../core/responsive/app_responsive.dart';

enum LoaderType {
  circular,
  linear,
  dots,
  pulse,
  wave,
}

class AppLoader extends StatelessWidget {
  final LoaderType type;
  final double? size;
  final Color? color;
  final double strokeWidth;
  final String? label;
  final bool fullScreen;
  final Color? backgroundColor;

  const AppLoader({
    super.key,
    this.type = LoaderType.circular,
    this.size,
    this.color,
    this.strokeWidth = 4,
    this.label,
    this.fullScreen = false,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);
    final loaderColor = color ?? AppColors.primaryBlue;

    Widget loader = _buildLoader(sizes, loaderColor);

    if (label != null && label!.isNotEmpty) {
      loader = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          loader,
          SizedBox(height: sizes.paddingMedium),
          Text(
            label!,
            style: TextStyle(
              fontSize: sizes.fontSmall,
              color: loaderColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    }

    if (fullScreen) {
      return Container(
        color: backgroundColor ?? Colors.black.withOpacity(0.3),
        child: Center(child: loader),
      );
    }

    return Center(child: loader);
  }

  Widget _buildLoader(ResponsiveSizes sizes, Color color) {
    final loaderSize = size ?? sizes.scale(48, tabletSize: 56);

    switch (type) {
      case LoaderType.circular:
        return SizedBox(
          width: loaderSize,
          height: loaderSize,
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(color),
            strokeWidth: strokeWidth,
          ),
        );
      case LoaderType.linear:
        return SizedBox(
          width: loaderSize * 2,
          child: LinearProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: strokeWidth,
          ),
        );
      case LoaderType.dots:
        return _buildDotsLoader(loaderSize, color);
      case LoaderType.pulse:
        return _buildPulseLoader(loaderSize, color);
      case LoaderType.wave:
        return _buildWaveLoader(loaderSize, color);
    }
  }

  Widget _buildDotsLoader(double size, Color color) {
    return SizedBox(
      width: size,
      height: size / 2,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (index) {
          return _AnimatedDot(color: color, index: index);
        }),
      ),
    );
  }

  Widget _buildPulseLoader(double size, Color color) {
    return SizedBox(
      width: size,
      height: size,
      child: _PulseLoader(color: color),
    );
  }

  Widget _buildWaveLoader(double size, Color color) {
    return SizedBox(
      width: size * 2,
      height: size,
      child: _WaveLoader(color: color),
    );
  }
}

class _AnimatedDot extends StatefulWidget {
  final Color color;
  final int index;

  const _AnimatedDot({
    Key? key,
    required this.color,
    required this.index,
  }) : super(key: key);

  @override
  State<_AnimatedDot> createState() => _AnimatedDotState();
}

class _AnimatedDotState extends State<_AnimatedDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    Future.delayed(Duration(milliseconds: widget.index * 150));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: Container(
        width: 10,
        height: 10,
        margin: EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _PulseLoader extends StatefulWidget {
  final Color color;

  const _PulseLoader({required this.color});

  @override
  State<_PulseLoader> createState() => _PulseLoaderState();
}

class _PulseLoaderState extends State<_PulseLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ScaleTransition(
        scale: _animation,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: widget.color.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WaveLoader extends StatefulWidget {
  final Color color;

  const _WaveLoader({required this.color});

  @override
  State<_WaveLoader> createState() => _WaveLoaderState();
}

class _WaveLoaderState extends State<_WaveLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            final offset = (_controller.value * 5) - index;
            final height = 20 + (20 * (1 - (offset.abs() % 1.0)));
            return Container(
              width: 6,
              height: height,
              margin: EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        );
      },
    );
  }
}

class AppLoadingDialog extends StatelessWidget {
  final String message;
  final bool dismissible;

  const AppLoadingDialog({
    Key? key,
    required this.message,
    this.dismissible = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return WillPopScope(
      onWillPop: () async => dismissible,
      child: Dialog(
        backgroundColor: AppColors.cardBgDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: EdgeInsets.all(sizes.paddingXLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppLoader(
                type: LoaderType.circular,
                size: sizes.scale(48, tabletSize: 56),
              ),
              SizedBox(height: sizes.paddingXLarge),
              Text(
                message,
                style: TextStyle(
                  fontSize: sizes.fontMedium,
                  color: AppColors.white,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### `lib/shared/app_widgets/app_toast.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_color.dart';
import '../../core/responsive/app_responsive.dart';

enum ToastType {
  success,
  error,
  warning,
  info,
  custom,
}

class AppToast {
  static Future<void> show(
    BuildContext context, {
    required String message,
    ToastType type = ToastType.info,
    Duration duration = const Duration(seconds: 3),
    Color? backgroundColor,
    Color? textColor,
    Widget? customIcon,
    VoidCallback? onDismiss,
  }) async {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => _AppToastWidget(
        message: message,
        type: type,
        duration: duration,
        backgroundColor: backgroundColor,
        textColor: textColor,
        customIcon: customIcon,
        onDismiss: () {
          overlayEntry.remove();
          onDismiss?.call();
        },
      ),
    );

    overlay.insert(overlayEntry);

    await Future.delayed(duration);
    if (overlayEntry.mounted) {
      overlayEntry.remove();
    }
  }

  static Future<void> success(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) =>
      show(
        context,
        message: message,
        type: ToastType.success,
        duration: duration,
      );

  static Future<void> error(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) =>
      show(
        context,
        message: message,
        type: ToastType.error,
        duration: duration,
      );

  static Future<void> warning(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) =>
      show(
        context,
        message: message,
        type: ToastType.warning,
        duration: duration,
      );

  static Future<void> info(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) =>
      show(
        context,
        message: message,
        type: ToastType.info,
        duration: duration,
      );
}

class _AppToastWidget extends StatelessWidget {
  final String message;
  final ToastType type;
  final Duration duration;
  final Color? backgroundColor;
  final Color? textColor;
  final Widget? customIcon;
  final VoidCallback onDismiss;

  const _AppToastWidget({
    Key? key,
    required this.message,
    required this.type,
    required this.duration,
    this.backgroundColor,
    this.textColor,
    this.customIcon,
    required this.onDismiss,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Positioned(
      left: sizes.paddingMedium,
      right: sizes.paddingMedium,
      top: sizes.paddingXLarge,
      child: Center(
        child: _buildToastContent(sizes),
      ),
    );
  }

  Widget _buildToastContent(ResponsiveSizes sizes) {
    return Container(
      constraints: BoxConstraints(
        maxWidth: sizes.isPhone ? sizes.screenWidth * 0.85 : 500,
      ),
      padding: EdgeInsets.all(sizes.paddingMedium),
      decoration: BoxDecoration(
        color: backgroundColor ?? _getBackgroundColor(),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            spreadRadius: 2,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildIcon(sizes),
          SizedBox(width: sizes.paddingMedium),
          Flexible(
            child: Text(
              message,
              style: TextStyle(
                fontSize: sizes.fontRegular,
                fontWeight: FontWeight.w500,
                color: textColor ?? _getTextColor(),
                decoration: TextDecoration.none,
              ),
            ),
          ),
          SizedBox(width: sizes.paddingSmall),
          GestureDetector(
            onTap: onDismiss,
            child: Icon(
              Icons.close,
              color: textColor ?? _getTextColor(),
              size: sizes.fontMedium,
            ),
          ),
        ],
      ),
    )
        .animate()
        .scaleXY(
          begin: 0.8,
          end: 1.0,
          duration: 300.ms,
          curve: Curves.easeOut,
        )
        .fadeIn(duration: 300.ms, curve: Curves.easeOut)
        .move(
          begin: Offset(0, -30),
          end: Offset.zero,
          duration: 300.ms,
          curve: Curves.easeOut,
        );
  }

  Widget _buildIcon(ResponsiveSizes sizes) {
    if (customIcon != null) {
      return SizedBox(
        width: sizes.fontLarge,
        height: sizes.fontLarge,
        child: customIcon,
      );
    }

    IconData icon;
    Color iconColor;

    switch (type) {
      case ToastType.success:
        icon = Icons.check_circle;
        iconColor = AppColors.emeraldGreen;
        break;
      case ToastType.error:
        icon = Icons.error;
        iconColor = AppColors.error;
        break;
      case ToastType.warning:
        icon = Icons.warning;
        iconColor = AppColors.warning;
        break;
      case ToastType.info:
        icon = Icons.info;
        iconColor = AppColors.primaryBlue;
        break;
      case ToastType.custom:
        icon = Icons.info;
        iconColor = AppColors.primaryBlue;
        break;
    }

    return Icon(
      icon,
      color: iconColor,
      size: sizes.fontLarge,
    )
        .animate()
        .rotate(
          duration: 600.ms,
          begin: 0,
          end: 0.1,
          curve: Curves.easeInOut,
        )
        .then()
        .rotate(
          duration: 600.ms,
          begin: 0.1,
          end: 0,
          curve: Curves.easeInOut,
        );
  }

  Color _getBackgroundColor() {
    switch (type) {
      case ToastType.success:
        return AppColors.emeraldGreen;
      case ToastType.error:
        return AppColors.error;
      case ToastType.warning:
        return AppColors.warning;
      case ToastType.info:
        return AppColors.primaryBlue;
      case ToastType.custom:
        return AppColors.primaryBlue;
    }
  }

  Color _getTextColor() {
    return Colors.white;
  }
}

class AppSnackBar {
  static void show(
    BuildContext context, {
    required String message,
    ToastType type = ToastType.info,
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) {
    final sizes = ResponsiveSizes(context);
    final backgroundColor = _getBackgroundColor(type);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(
            color: Colors.white,
            fontSize: sizes.fontRegular,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: backgroundColor,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(sizes.paddingMedium),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        action: action,
      ),
    );
  }

  static void success(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) =>
      show(
        context,
        message: message,
        type: ToastType.success,
        duration: duration,
      );

  static void error(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) =>
      show(
        context,
        message: message,
        type: ToastType.error,
        duration: duration,
      );

  static void warning(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) =>
      show(
        context,
        message: message,
        type: ToastType.warning,
        duration: duration,
      );

  static void info(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) =>
      show(
        context,
        message: message,
        type: ToastType.info,
        duration: duration,
      );

  static Color _getBackgroundColor(ToastType type) {
    switch (type) {
      case ToastType.success:
        return AppColors.emeraldGreen;
      case ToastType.error:
        return AppColors.error;
      case ToastType.warning:
        return AppColors.warning;
      case ToastType.info:
        return AppColors.primaryBlue;
      case ToastType.custom:
        return AppColors.primaryBlue;
    }
  }
}
```

## Excluded Feature Files

Do not assume these files are missing. They are present in the project but intentionally not included here:

```text
lib/features/authentication/
lib/features/splash_screen/
lib/features/business_setup/
```

The current `main.dart` imports both `BusinessSetupScreen` and `SplashScreen`, but only `BusinessSetupScreen` is used as `home`.

## Recommended Next Steps

1. Clean up lint issues in the current shared files.
2. Fix `ImagePickerHelper.pickImageWithOptions` so it returns the selected file without popping the route twice.
3. Decide the real startup flow: splash -> auth -> business setup -> home.
4. Confirm asset paths for Google/Apple logos. The constants currently reference a mix of `.png` and `.svg` paths.
5. Add named routes or a routing package once the screen flow is stable.
6. Add state management only when needed. Keep it simple until data flow becomes shared across screens.
