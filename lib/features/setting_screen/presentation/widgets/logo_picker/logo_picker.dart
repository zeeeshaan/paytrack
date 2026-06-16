import 'dart:io';

import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_text.dart';
import 'package:paytrack/core/helper/image_picker.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/shared/app_widgets/app_button.dart';

class BusinessLogoPicker extends StatelessWidget {
  final String? currentImagePath;
  final ValueChanged<String?> onImageSelected;

  const BusinessLogoPicker({
    super.key,
    this.currentImagePath,
    required this.onImageSelected,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);
    final hasLogo = currentImagePath != null;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(sizes.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.lightGray,
        borderRadius: BorderRadius.circular(sizes.cardBorderRadius),
        border: Border.all(color: AppColors.mediumGray),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 112,
            width: 112,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: hasLogo ? AppColors.primaryBlue : AppColors.mediumGray,
                width: hasLogo ? 2 : 1,
              ),
            ),
            child: hasLogo
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(
                      File(currentImagePath!),
                      fit: BoxFit.cover,
                    ),
                  )
                : Icon(
                    Icons.storefront_rounded,
                    size: 44,
                    color: AppColors.darkGray.withOpacity(0.6),
                  ),
          ),
          SizedBox(height: sizes.paddingMedium),
          const AppText(
            'Upload your business logo',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.darkText,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: sizes.paddingXSmall),
          const AppText(
            'PNG or JPG, max 5 MB',
            fontSize: 12,
            color: AppColors.darkGray,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: sizes.paddingMedium),
          AppButton(
            text: hasLogo ? 'Change Logo' : 'Upload Logo',
            type: ButtonType.outline,
            size: ButtonSize.medium,
            width: sizes.isPhone ? sizes.screenWidth * 0.55 : 220,
            customBackgroundColor: AppColors.white,
            customTextColor: AppColors.primaryBlue,
            onPressed: () async {
              final file = await ImagePickerHelper.pickImageWithOptions(
                context,
              );
              if (file != null) {
                onImageSelected(file.path);
              }
            },
          ),
        ],
      ),
    );
  }
}
