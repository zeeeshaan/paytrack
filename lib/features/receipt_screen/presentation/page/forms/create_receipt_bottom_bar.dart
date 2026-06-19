import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/shared/app_widgets/app_button.dart';

Widget createReceiptBottomBar(
  ResponsiveSizes sizes, {
  required bool isSaving,
  required bool canSave,
  required VoidCallback? onPreview,
  required VoidCallback onSave,
}) {
  return Container(
    padding: EdgeInsets.fromLTRB(
      sizes.paddingMedium,
      sizes.paddingMedium,
      sizes.paddingMedium,
      sizes.paddingLarge,
    ),
    decoration: const BoxDecoration(
      color: AppColors.white,
      border: Border(top: BorderSide(color: AppColors.mediumGray)),
    ),
    child: Row(
      children: [
        Expanded(
          child: AppButton(
            text: AppStrings.previewReceipt,
            type: ButtonType.outline,
            customBackgroundColor: AppColors.white,
            customTextColor: AppColors.primaryBlue,
            onPressed: isSaving ? null : onPreview,
          ),
        ),
        SizedBox(width: sizes.paddingMedium),
        Expanded(
          child: AppButton(
            text: AppStrings.saveReceipt,
            type: ButtonType.success,
            onPressed: isSaving || !canSave ? null : onSave,
          ),
        ),
      ],
    ),
  );
}
