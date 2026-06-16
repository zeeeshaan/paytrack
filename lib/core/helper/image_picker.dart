import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImagePickerHelper {
  static final ImagePicker _imagePicker = ImagePicker();

  /// Pick image from gallery
  static Future<File?> pickImageFromGallery() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        return File(pickedFile.path);
      }
      return null;
    } catch (e) {
      print('Error picking image from gallery: $e');
      return null;
    }
  }

  /// Pick image from camera
  static Future<File?> pickImageFromCamera() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        return File(pickedFile.path);
      }
      return null;
    } catch (e) {
      print('Error picking image from camera: $e');
      return null;
    }
  }

  /// Show dialog to choose between gallery and camera
  static Future<File?> pickImageWithOptions(
      BuildContext context,
      ) async {
    return showDialog<File?>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Select Image'),
          content: const Text('Choose image source'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final file = await pickImageFromCamera();
                // Return file through navigator result
                Navigator.of(context).pop(file);
              },
              child: const Text('Camera'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final file = await pickImageFromGallery();
                // Return file through navigator result
                Navigator.of(context).pop(file);
              },
              child: const Text('Gallery'),
            ),
          ],
        );
      },
    );
  }

  /// Validate if file is an image
  static bool isValidImageFile(File? file) {
    if (file == null) return false;
    final validExtensions = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
    final extension = file.path.split('.').last.toLowerCase();
    return validExtensions.contains(extension);
  }

  /// Get file size in MB
  static double getFileSizeInMB(File file) {
    int sizeInBytes = file.lengthSync();
    double sizeInMB = sizeInBytes / (1024 * 1024);
    return sizeInMB;
  }

  /// Validate file size (max 5MB)
  static bool isValidFileSize(File? file, {double maxSizeMB = 5.0}) {
    if (file == null) return false;
    double sizeInMB = getFileSizeInMB(file);
    return sizeInMB <= maxSizeMB;
  }
}