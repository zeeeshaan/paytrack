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
    final overlay = Overlay.of(context, rootOverlay: true);
    late OverlayEntry overlayEntry;
    var dismissed = false;

    void removeEntry() {
      if (dismissed) return;
      dismissed = true;
      if (overlayEntry.mounted) {
        overlayEntry.remove();
      }
      onDismiss?.call();
    }

    overlayEntry = OverlayEntry(
      builder: (context) => _AppToastWidget(
        message: message,
        type: type,
        duration: duration,
        backgroundColor: backgroundColor,
        textColor: textColor,
        customIcon: customIcon,
        onDismiss: removeEntry,
      ),
    );

    overlay.insert(overlayEntry);

    await Future.delayed(duration);
    removeEntry();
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
    required this.message,
    required this.type,
    required this.duration,
    this.backgroundColor,
    this.textColor,
    this.customIcon,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);
    final accent = _accentColor();
    final topInset = MediaQuery.of(context).padding.top;

    return Positioned(
      left: sizes.paddingMedium,
      right: sizes.paddingMedium,
      top: topInset + sizes.paddingXLarge,
      child: Center(
        child: _buildToastContent(sizes, accent),
      ),
    );
  }

  Widget _buildToastContent(ResponsiveSizes sizes, Color accent) {
    final bg = backgroundColor ?? const Color(0xFF151B2E).withValues(alpha: 0.97);
    final fg = textColor ?? AppColors.white;

    return Material(
      color: Colors.transparent,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: sizes.isPhone ? sizes.screenWidth * 0.92 : 500,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: sizes.paddingMedium,
          vertical: sizes.paddingMedium - 2,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: accent.withValues(alpha: 0.45),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.22),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            _buildIconBadge(sizes, accent),
            SizedBox(width: sizes.paddingMedium),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: sizes.fontRegular,
                  fontWeight: FontWeight.w600,
                  color: fg,
                  height: 1.35,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
            SizedBox(width: sizes.paddingSmall),
            GestureDetector(
              onTap: onDismiss,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  Icons.close_rounded,
                  color: fg.withValues(alpha: 0.55),
                  size: sizes.fontMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 280.ms, curve: Curves.easeOutCubic)
        .slideY(
          begin: -0.35,
          end: 0,
          duration: 320.ms,
          curve: Curves.easeOutCubic,
        )
        .scaleXY(
          begin: 0.94,
          end: 1,
          duration: 320.ms,
          curve: Curves.easeOutBack,
        );
  }

  Widget _buildIconBadge(ResponsiveSizes sizes, Color accent) {
    if (customIcon != null) {
      return SizedBox(
        width: 40,
        height: 40,
        child: customIcon,
      );
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accent,
            Color.lerp(accent, Colors.black, 0.18)!,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(
        _iconData(),
        color: AppColors.white,
        size: sizes.fontLarge,
      ),
    );
  }

  IconData _iconData() {
    switch (type) {
      case ToastType.success:
        return Icons.check_rounded;
      case ToastType.error:
        return Icons.error_outline_rounded;
      case ToastType.warning:
        return Icons.warning_amber_rounded;
      case ToastType.info:
      case ToastType.custom:
        return Icons.info_outline_rounded;
    }
  }

  Color _accentColor() {
    switch (type) {
      case ToastType.success:
        return AppColors.emeraldGreen;
      case ToastType.error:
        return AppColors.error;
      case ToastType.warning:
        return AppColors.warning;
      case ToastType.info:
      case ToastType.custom:
        return AppColors.primaryBlue;
    }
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
    AppToast.show(
      context,
      message: message,
      type: type,
      duration: duration,
    );
  }

  static void success(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) =>
      AppToast.success(context, message: message, duration: duration);

  static void error(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) =>
      AppToast.error(context, message: message, duration: duration);

  static void warning(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) =>
      AppToast.warning(context, message: message, duration: duration);

  static void info(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) =>
      AppToast.info(context, message: message, duration: duration);
}
