import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';

class ReceiptSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  const ReceiptSearchBar({super.key, required this.controller, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: TextStyle(
        fontSize: sizes.fontRegular,
        color: AppColors.darkText,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: AppStrings.searchReceiptsHint,
        hintStyle: TextStyle(
          fontSize: sizes.fontRegular,
          color: AppColors.textFieldPlaceholder,
          fontWeight: FontWeight.w400,
        ),
        prefixIcon: Icon(
          Icons.search_rounded,
          color: AppColors.darkGray,
          size: sizes.fontXLarge,
        ),
        filled: true,
        fillColor: AppColors.white,
        contentPadding: EdgeInsets.symmetric(
          horizontal: sizes.paddingMedium,
          vertical: sizes.paddingMedium,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: AppColors.mediumGray),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: AppColors.mediumGray),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(
            color: AppColors.primaryBlue,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
