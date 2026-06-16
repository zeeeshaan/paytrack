class AppConstants {
  // Asset Paths - Images
  static const String assetPath = 'assets/images';
  static const String iconPath = 'assets/icons';
  static const String lottie = 'assets/lottie';

  // App Logo
  static const String appLogo = 'assets/images/paytrack_app_icon.png';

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
