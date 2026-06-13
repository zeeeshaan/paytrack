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