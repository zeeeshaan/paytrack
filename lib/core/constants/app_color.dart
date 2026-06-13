import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primaryBlue = Color(0xFF1E40AF); // Main blue for buttons/headers
  static const Color primaryDark = Color(0xFF1A1F35); // Dark background
  static const Color primaryDarkest = Color(0xFF0F172A); // Darkest background

  // Secondary Colors
  static const Color emeraldGreen = Color(0xFF059669); // Success/Received payments
  static const Color amberGold = Color(0xFFF59E0B); // Pending/Alerts/Highlights

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF); // Pure white
  static const Color lightGray = Color(0xFFF9FAFB); // Light gray background
  static const Color mediumGray = Color(0xFFE5E7EB); // Border/Divider gray
  static const Color darkGray = Color(0xFF6B7280); // Secondary text
  static const Color darkText = Color(0xFF111827); // Primary text

  // Status Colors
  static const Color success = Color(0xFF059669); // Green for success
  static const Color warning = Color(0xFFF59E0B); // Amber for warnings
  static const Color error = Color(0xFFDC2626); // Red for errors
  static const Color info = Color(0xFF1E40AF); // Blue for info

  // Gradient Colors
  static const List<Color> splashGradient = [
    Color(0xFF1E40AF), // Blue start
    Color(0xFF059669), // Emerald end
  ];

  static const List<Color> darkGradient = [
    Color(0xFF0F172A), // Darkest
    Color(0xFF1A1F35), // Dark
  ];

  // Additional UI Colors
  static const Color cardBgDark = Color(0xFF1A1F35); // Card background on dark theme
  static const Color cardBgLight = Color(0xFFFFFFFF); // Card background on light theme
  static const Color inputBorder = Color(0xFFE5E7EB); // Input border color
  static const Color inputFocusBorder = Color(0xFF1E40AF); // Input focus border
  static const Color inputErrorBorder = Color(0xFFDC2626); // Input error border
  static const Color textFieldPlaceholder = Color(0xFF9CA3AF); // Placeholder text

  // Currency Colors (for different currencies in receipts)
  static const Color currencyUSD = Color(0xFF1E40AF); // USD - Blue
  static const Color currencyEUR = Color(0xFF059669); // EUR - Green
  static const Color currencyGBP = Color(0xFFF59E0B); // GBP - Amber
  static const Color currencyPKR = Color(0xFF8B5CF6); // PKR - Purple
  static const Color currencyCAD = Color(0xFFEF4444); // CAD - Red
  static const Color currencyAUD = Color(0xFF06B6D4); // AUD - Cyan
  static const Color currencyINR = Color(0xFFF97316); // INR - Orange
  static const Color currencyJPY = Color(0xFFEC4899); // JPY - Pink

  // Shadow Color
  static const Color shadow = Color(0x1F000000); // Shadow with opacity

  // Overlay Colors
  static const Color overlayDark = Color(0x80000000); // Dark overlay
  static const Color overlayLight = Color(0x80FFFFFF); // Light overlay

  // Social Login Colors
  static const Color googleBg = Color(0xFFFAFAFA); // Google button background
  static const Color appleBg = Color(0xFF000000); // Apple button background

  // Helper method to get color from currency code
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

  // Helper method for theme colors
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

  // Theme Data for Light Theme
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

  // Theme Data for Dark Theme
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

// Color Extensions for easier usage
extension ColorExtension on Color {
  Color withOpacityValue(double opacity) {
    return withOpacity(opacity);
  }

  /// Get contrasting text color (white or black) based on background color
  Color getContrastingTextColor() {
    final luminance = computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}