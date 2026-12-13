import 'dart:io';

Future<void> downloadFileImpl({
  required List<int> bytes,
  required String fileName,
  String mimeType = 'application/octet-stream',
}) async {
  String? downloadsPath;
  if (Platform.isMacOS || Platform.isLinux) {
    final home = Platform.environment['HOME'];
    if (home != null) {
      downloadsPath = '$home/Downloads';
    }
  } else if (Platform.isWindows) {
    final userProfile = Platform.environment['USERPROFILE'];
    if (userProfile != null) {
      downloadsPath = '$userProfile\\Downloads';
    }
  }

  final dir = downloadsPath != null ? Directory(downloadsPath) : Directory.current;
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }

  final file = File('${dir.path}/$fileName');
  await file.writeAsBytes(bytes);
}
