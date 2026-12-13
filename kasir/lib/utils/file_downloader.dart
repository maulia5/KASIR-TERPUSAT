import 'file_downloader_stub.dart'
    if (dart.library.html) 'file_downloader_web.dart'
    if (dart.library.io) 'file_downloader_io.dart';

class FileDownloader {
  static Future<void> downloadFile({
    required List<int> bytes,
    required String fileName,
    String mimeType = 'application/octet-stream',
  }) {
    return downloadFileImpl(
      bytes: bytes,
      fileName: fileName,
      mimeType: mimeType,
    );
  }
}
