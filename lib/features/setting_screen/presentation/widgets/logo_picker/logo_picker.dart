import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_text.dart';
import 'package:paytrack/core/helper/image_picker.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/shared/app_widgets/app_button.dart';

class BusinessLogoPicker extends StatelessWidget {
  const BusinessLogoPicker({
    super.key,
    this.localImagePath,
    this.networkImageUrl,
    required this.onImageSelected,
    this.isLoading = false,
  });

  final String? localImagePath;
  final String? networkImageUrl;
  final ValueChanged<File> onImageSelected;
  final bool isLoading;

  bool get _hasLocalLogo =>
      localImagePath != null && localImagePath!.trim().isNotEmpty;

  bool get _hasNetworkLogo =>
      !_hasLocalLogo &&
      networkImageUrl != null &&
      networkImageUrl!.trim().isNotEmpty;

  bool get hasLogo => _hasLocalLogo || _hasNetworkLogo;

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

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
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: _buildLogoPreview(),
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
            isLoading: isLoading,
            isEnabled: !isLoading,
            onPressed: isLoading
                ? null
                : () async {
                    final file = await ImagePickerHelper.pickImageWithOptions(
                      context,
                      cropTitle: 'Crop Logo',
                    );
                    if (file != null) {
                      onImageSelected(file);
                    }
                  },
          ),
        ],
      ),
    );
  }

  Widget _buildLogoPreview() {
    if (_hasLocalLogo) {
      return Image.file(
        File(localImagePath!),
        fit: BoxFit.cover,
        width: 112,
        height: 112,
        errorBuilder: (_, _, _) => _placeholderIcon(),
      );
    }

    if (_hasNetworkLogo) {
      return CachedNetworkImage(
        imageUrl: networkImageUrl!,
        fit: BoxFit.cover,
        width: 112,
        height: 112,
        placeholder: (_, _) => const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        errorWidget: (_, _, _) => _placeholderIcon(),
      );
    }

    return _placeholderIcon();
  }

  Widget _placeholderIcon() {
    return Icon(
      Icons.storefront_rounded,
      size: 44,
      color: AppColors.darkGray.withValues(alpha: 0.6),
    );
  }
}
