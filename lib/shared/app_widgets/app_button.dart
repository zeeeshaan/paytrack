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
        onPressed: widget.isEnabled && !widget.isLoading
            ? _onButtonPressed
            : null,
        child: _buildButtonContent(textColor, fontSize, sizes),
      );
    }

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor:
        widget.isEnabled ? backgroundColor : backgroundColor.withOpacity(0.5),
        foregroundColor: textColor,
        disabledBackgroundColor:
        backgroundColor.withOpacity(0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            widget.borderRadius ?? 12,
          ),
        ),
        padding: widget.padding ?? EdgeInsets.zero,
        elevation: 0,
      ),
      onPressed: widget.isEnabled && !widget.isLoading
          ? _onButtonPressed
          : null,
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