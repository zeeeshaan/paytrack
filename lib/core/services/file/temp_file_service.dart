import 'dart:io';
import 'dart:typed_data';

class TempFileService {
  TempFileService._();

  static final TempFileService instance = TempFileService._();

  Future<File> writeTempFile({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final file = File('${Directory.systemTemp.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }
}
