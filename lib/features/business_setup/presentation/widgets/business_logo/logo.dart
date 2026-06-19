import 'dart:io';

import 'package:flutter/material.dart';
import '../../../../../core/helper/image_picker.dart';
import '../../../../../core/responsive/app_responsive.dart';
import '../../../../../shared/app_widgets/app_toast.dart';

class BusinessLogoUpload extends StatefulWidget {
  final Function(File?)? onImageSelected;
  final File? selectedImage;

  const BusinessLogoUpload({
    super.key,
    this.onImageSelected,
    this.selectedImage,
  });

  @override
  State<BusinessLogoUpload> createState() => _BusinessLogoUploadState();
}

class _BusinessLogoUploadState extends State<BusinessLogoUpload> {
  File? get _displayImage => widget.selectedImage;

  Future<void> _handleImageUpload() async {
    final file = await ImagePickerHelper.pickImageWithOptions(
      context,
      cropTitle: 'Crop Logo',
    );

    if (!mounted || file == null) return;
    _updateImage(file);
  }

  void _updateImage(File file) {
    if (!ImagePickerHelper.isValidImageFile(file)) {
      AppToast.error(
        context,
        message: 'Please select a valid image (PNG, JPG)',
      );
      return;
    }

    if (!ImagePickerHelper.isValidFileSize(file)) {
      AppToast.error(
        context,
        message: 'Image size must be less than 5MB',
      );
      return;
    }

    widget.onImageSelected?.call(file);

    AppToast.success(
      context,
      message: 'Logo uploaded successfully',
    );
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Business Logo',
              style: TextStyle(
                fontSize: sizes.fontSmall,
                fontWeight: FontWeight.w600,
                color: Color(0xFF111827),
              ),
            ),
            SizedBox(width: sizes.paddingSmall),
            Text(
              'optional',
              style: TextStyle(
                fontSize: sizes.fontSmall,
                fontWeight: FontWeight.w400,
                color: Color(0xFF9CA3AF),
              ),
            ),
          ],
        ),
        SizedBox(height: sizes.paddingMedium),
        GestureDetector(
          onTap: _handleImageUpload,
          child: Container(
            width: double.infinity,
            height: sizes.scale(150, tabletSize: 180),
            decoration: BoxDecoration(
              border: Border.all(
                color: Color(0xFFD1D5DB),
                width: 2,
                style: BorderStyle.solid,
              ),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            child: _displayImage != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      _displayImage!,
                      fit: BoxFit.cover,
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.crop_rounded,
                        size: sizes.scale(40, tabletSize: 50),
                        color: Color(0xFF9CA3AF),
                      ),
                      SizedBox(height: sizes.paddingSmall),
                      Text(
                        'Upload logo',
                        style: TextStyle(
                          fontSize: sizes.fontMedium,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Tap to pick & crop · PNG, JPG',
                        style: TextStyle(
                          fontSize: sizes.fontSmall,
                          color: Color(0xFF9CA3AF),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
