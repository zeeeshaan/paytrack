import 'package:flutter/material.dart';
import '../../../../../core/helper/image_picker.dart';
import '../../../../../core/responsive/app_responsive.dart';

import 'dart:io';
import 'package:flutter/material.dart';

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
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _selectedImage = widget.selectedImage;
  }

  Future<void> _handleImageUpload() async {
    try {
      // Show dialog to choose between camera and gallery
      final File? pickedFile = await showDialog<File?>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            backgroundColor: Colors.white,
            title: const Text(
              'Select Image',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            content: const Text(
              'Choose where to pick your business logo from',
              style: TextStyle(
                color: Color(0xFF6B7280),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Color(0xFF6B7280)),
                ),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  final file = await ImagePickerHelper.pickImageFromCamera();
                  if (mounted) {
                    _updateImage(file);
                  }
                },
                child: const Text(
                  'Camera',
                  style: TextStyle(color: Color(0xFF1E40AF)),
                ),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  final file = await ImagePickerHelper.pickImageFromGallery();
                  if (mounted) {
                    _updateImage(file);
                  }
                },
                child: const Text(
                  'Gallery',
                  style: TextStyle(color: Color(0xFF1E40AF)),
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (mounted) {
        await AppToast.error(
          context,
          message: 'Failed to pick image',
        );
      }
    }
  }

  void _updateImage(File? file) {
    if (file == null) return;

    // Validate image
    if (!ImagePickerHelper.isValidImageFile(file)) {
      AppToast.error(
        context,
        message: 'Please select a valid image (PNG, JPG)',
      );
      return;
    }

    // Validate file size
    if (!ImagePickerHelper.isValidFileSize(file)) {
      AppToast.error(
        context,
        message: 'Image size must be less than 5MB',
      );
      return;
    }

    setState(() {
      _selectedImage = file;
    });

    // Call callback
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
            child: _selectedImage != null
                ? ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(
                _selectedImage!,
                fit: BoxFit.cover,
              ),
            )
                : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.cloud_upload_outlined,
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
                  'Tap to browse · PNG, JPG',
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