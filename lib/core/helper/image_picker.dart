import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:paytrack/core/constants/app_color.dart';

class ImagePickerHelper {
  static final ImagePicker _imagePicker = ImagePicker();

  static Future<File?> pickImageFromGallery({bool crop = true}) async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );

      if (pickedFile == null) return null;
      return crop ? await _cropImage(File(pickedFile.path)) : File(pickedFile.path);
    } catch (_) {
      return null;
    }
  }

  static Future<File?> pickImageFromCamera({bool crop = true}) async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 90,
      );

      if (pickedFile == null) return null;
      return crop ? await _cropImage(File(pickedFile.path)) : File(pickedFile.path);
    } catch (_) {
      return null;
    }
  }

  /// Shows source picker, optional square crop, returns final image file.
  static Future<File?> pickImageWithOptions(
    BuildContext context, {
    bool crop = true,
    String cropTitle = 'Crop Image',
    CropAspectRatio? aspectRatio,
  }) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.primaryDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Select image source',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_rounded,
                    color: AppColors.white,
                  ),
                  title: const Text(
                    'Gallery',
                    style: TextStyle(color: AppColors.white),
                  ),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(ImageSource.gallery),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.photo_camera_rounded,
                    color: AppColors.white,
                  ),
                  title: const Text(
                    'Camera',
                    style: TextStyle(color: AppColors.white),
                  ),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(ImageSource.camera),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null) return null;

    final pickedFile = await _imagePicker.pickImage(
      source: source,
      imageQuality: 90,
    );

    if (pickedFile == null) return null;

    final file = File(pickedFile.path);
    if (!crop) return file;

    return _cropImage(
      file,
      title: cropTitle,
      aspectRatio: aspectRatio,
    );
  }

  static Future<File?> _cropImage(
    File file, {
    String title = 'Crop Image',
    CropAspectRatio? aspectRatio,
  }) async {
    try {
      final cropped = await ImageCropper().cropImage(
        sourcePath: file.path,
        aspectRatio: aspectRatio ?? const CropAspectRatio(ratioX: 1, ratioY: 1),
        compressQuality: 90,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: title,
            toolbarColor: AppColors.primaryDark,
            toolbarWidgetColor: AppColors.white,
            activeControlsWidgetColor: AppColors.primaryBlue,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: aspectRatio != null,
          ),
          IOSUiSettings(
            title: title,
            aspectRatioLockEnabled: aspectRatio != null,
            resetAspectRatioEnabled: aspectRatio == null,
          ),
        ],
      );

      if (cropped == null) return null;
      return File(cropped.path);
    } catch (_) {
      return file;
    }
  }

  static bool isValidImageFile(File? file) {
    if (file == null) return false;
    const validExtensions = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
    final extension = file.path.split('.').last.toLowerCase();
    return validExtensions.contains(extension);
  }

  static double getFileSizeInMB(File file) {
    final sizeInBytes = file.lengthSync();
    return sizeInBytes / (1024 * 1024);
  }

  static bool isValidFileSize(File? file, {double maxSizeMB = 5.0}) {
    if (file == null) return false;
    return getFileSizeInMB(file) <= maxSizeMB;
  }

  static String? cacheBustedUrl(String? url, {int? version}) {
    if (url == null || url.trim().isEmpty) return null;
    final uri = Uri.tryParse(url);
    if (uri == null) return url;
    final params = Map<String, String>.from(uri.queryParameters);
    params['v'] = (version ?? DateTime.now().millisecondsSinceEpoch).toString();
    return uri.replace(queryParameters: params).toString();
  }
}
