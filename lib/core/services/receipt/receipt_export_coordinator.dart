import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:paytrack/core/services/receipt/receipt_image_capture_service.dart';
import 'package:paytrack/core/services/receipt/receipt_pdf_service.dart';
import 'package:paytrack/core/services/receipt/receipt_save_service.dart';
import 'package:paytrack/core/services/receipt/receipt_share_service.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';
import 'package:screenshot/screenshot.dart';

class ReceiptExportCoordinator {
  ReceiptExportCoordinator._({
    ReceiptImageCaptureService? imageCaptureService,
    ReceiptPdfService? pdfService,
    ReceiptShareService? shareService,
    ReceiptSaveService? saveService,
  })  : _imageCaptureService =
            imageCaptureService ?? ReceiptImageCaptureService.instance,
        _pdfService = pdfService ?? ReceiptPdfService.instance,
        _shareService = shareService ?? ReceiptShareService.instance,
        _saveService = saveService ?? ReceiptSaveService.instance;

  static final ReceiptExportCoordinator instance = ReceiptExportCoordinator._();

  final ReceiptImageCaptureService _imageCaptureService;
  final ReceiptPdfService _pdfService;
  final ReceiptShareService _shareService;
  final ReceiptSaveService _saveService;

  Future<Uint8List> _buildDesignedPdf(
    ScreenshotController screenshotController,
  ) async {
    final imageBytes = await _imageCaptureService.capture(screenshotController);
    return _pdfService.generateFromReceiptImage(imageBytes);
  }

  Future<void> shareAsImage({
    required ReceiptItem receipt,
    required ScreenshotController screenshotController,
    Rect? sharePositionOrigin,
  }) async {
    final imageBytes = await _imageCaptureService.capture(screenshotController);
    await _shareService.shareImage(
      receipt: receipt,
      imageBytes: imageBytes,
      sharePositionOrigin: sharePositionOrigin,
    );
  }

  Future<void> shareAsPdf({
    required ReceiptItem receipt,
    required ScreenshotController screenshotController,
    Rect? sharePositionOrigin,
  }) async {
    final pdfBytes = await _buildDesignedPdf(screenshotController);
    await _shareService.sharePdf(
      receipt: receipt,
      pdfBytes: pdfBytes,
      sharePositionOrigin: sharePositionOrigin,
    );
  }

  Future<void> downloadPdf({
    required ReceiptItem receipt,
    required ScreenshotController screenshotController,
    Rect? sharePositionOrigin,
  }) async {
    final pdfBytes = await _buildDesignedPdf(screenshotController);

    if (Platform.isIOS) {
      await _shareService.sharePdf(
        receipt: receipt,
        pdfBytes: pdfBytes,
        sharePositionOrigin: sharePositionOrigin,
      );
      return;
    }

    await _saveService.savePdfToDevice(
      receipt: receipt,
      pdfBytes: pdfBytes,
    );
  }
}
