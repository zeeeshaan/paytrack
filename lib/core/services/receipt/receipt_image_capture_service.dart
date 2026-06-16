import 'dart:typed_data';

import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/error/app_exception.dart';
import 'package:screenshot/screenshot.dart';

class ReceiptImageCaptureService {
  ReceiptImageCaptureService._();

  static final ReceiptImageCaptureService instance =
      ReceiptImageCaptureService._();

  Future<Uint8List> capture(ScreenshotController controller) async {
    final bytes = await controller.capture(
      delay: const Duration(milliseconds: 20),
      pixelRatio: 3,
    );

    if (bytes == null) {
      throw AppException.storage(message: AppStrings.receiptExportFailed);
    }

    return bytes;
  }
}
