import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_color.dart';
import '../../core/responsive/app_responsive.dart';

/// Digits-only keyboard for phone fields.
final List<TextInputFormatter> kDigitsOnlyInputFormatters = [
  FilteringTextInputFormatter.digitsOnly,
];

/// Numbers with optional decimal for amounts.
final List<TextInputFormatter> kAmountInputFormatters = [
  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
];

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
  final List<TextInputFormatter>? inputFormatters;
  final VoidCallback? onEditingComplete;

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
    this.inputFormatters,
    this.onEditingComplete,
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
        // Label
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
        // TextField
        TextField(
          controller: widget.controller,
          focusNode: _focusNode,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          obscureText: widget.obscureText,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          minLines: widget.minLines,
          textInputAction: widget.textInputAction,
          onChanged: widget.onChanged,
          onEditingComplete: widget.onEditingComplete,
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
        // Error Text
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