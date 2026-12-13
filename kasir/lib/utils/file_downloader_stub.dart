Future<void> downloadFileImpl({
  required List<int> bytes,
  required String fileName,
  String mimeType = 'application/octet-stream',
}) async {
  throw UnsupportedError('Platform tidak didukung untuk mendownload file.');
}
