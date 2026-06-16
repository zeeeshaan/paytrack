import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';

class ReceiptSaveService {
  ReceiptSaveService._();

  static final ReceiptSaveService instance = ReceiptSaveService._();

  Future<String> savePdfToDevice({
    required ReceiptItem receipt,
    required Uint8List pdfBytes,
  }) async {
    final fileName = 'paytrack_receipt_${receipt.id}.pdf';
    Directory? directory = await getDownloadsDirectory();
    directory ??= await getApplicationDocumentsDirectory();

    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(pdfBytes, flush: true);
    return file.path;
  }
}
