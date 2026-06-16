import 'dart:typed_data';
import 'dart:ui';

import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/services/file/temp_file_service.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';
import 'package:share_plus/share_plus.dart';

class ReceiptShareService {
  ReceiptShareService._();

  static final ReceiptShareService instance = ReceiptShareService._();

  final TempFileService _tempFileService = TempFileService.instance;

  Future<void> shareImage({
    required ReceiptItem receipt,
    required Uint8List imageBytes,
    Rect? sharePositionOrigin,
  }) async {
    final file = await _tempFileService.writeTempFile(
      bytes: imageBytes,
      fileName: 'receipt_${receipt.id}.png',
    );

    await _shareFiles(
      files: [XFile(file.path, mimeType: 'image/png', name: file.uri.pathSegments.last)],
      receipt: receipt,
      sharePositionOrigin: sharePositionOrigin,
    );
  }

  Future<void> sharePdf({
    required ReceiptItem receipt,
    required Uint8List pdfBytes,
    Rect? sharePositionOrigin,
  }) async {
    final file = await _tempFileService.writeTempFile(
      bytes: pdfBytes,
      fileName: 'receipt_${receipt.id}.pdf',
    );

    await _shareFiles(
      files: [
        XFile(
          file.path,
          mimeType: 'application/pdf',
          name: file.uri.pathSegments.last,
        ),
      ],
      receipt: receipt,
      sharePositionOrigin: sharePositionOrigin,
    );
  }

  Future<void> _shareFiles({
    required List<XFile> files,
    required ReceiptItem receipt,
    Rect? sharePositionOrigin,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: files,
        text: _shareText(receipt),
        subject: _shareSubject(receipt),
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
  }

  String _shareText(ReceiptItem receipt) {
    return '${AppStrings.receiptLabel} #${receipt.id} — ${receipt.businessName}';
  }

  String _shareSubject(ReceiptItem receipt) {
    return '${AppStrings.receiptLabel} ${receipt.id}';
  }
}
