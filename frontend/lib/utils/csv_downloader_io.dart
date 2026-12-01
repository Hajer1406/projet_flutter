import 'dart:io';

Future<String> downloadCsvFile(String filename, String content) async {
  try {
    final downloadsDir = Directory('/storage/emulated/0/Download');
    if (await downloadsDir.exists()) {
      final file = File('${downloadsDir.path}/$filename');
      await file.writeAsString('\uFEFF$content');
      return 'Enregistré dans Téléchargements/$filename';
    }
  } catch (_) {}

  final tempFile = File('${Directory.systemTemp.path}/$filename');
  await tempFile.writeAsString('\uFEFF$content');
  return 'Enregistré dans ${tempFile.path}';
}
