import 'dart:io';

import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/errors/error_handler.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

/// The full address of a file the API gives as a path, e.g. `/api/files/media/3`.
String fileUrl(String path) =>
    path.startsWith('/') ? '${AppConfig.instance.baseUrl}$path' : path;

const _extensions = {
  'image/jpeg': '.jpg',
  'image/png': '.png',
  'image/webp': '.webp',
  'video/mp4': '.mp4',
  'video/quicktime': '.mov',
  'video/webm': '.webm',
  'application/pdf': '.pdf',
};

/// Downloads a file only its owner may see, then saves it to Downloads and opens it.
Future<String?> openPrivateFile(String path, {required String name}) async {
  if (path.trim().isEmpty) {
    return 'No file attached to this document or report.';
  }
  try {
    Directory? downloadDir;
    if (Platform.isAndroid) {
      downloadDir = Directory('/storage/emulated/0/Download');
    } else {
      downloadDir = await getDownloadsDirectory();
    }
    final targetDir = (downloadDir != null && downloadDir.existsSync()) ? downloadDir : await getTemporaryDirectory();

    var fileName = name.replaceAll(RegExp(r'[^\w.\- ]'), '_');
    if (!fileName.contains('.')) fileName += '.pdf';
    final file = File('${targetDir.path}/$fileName');

    await ApiClient.instance.download(fileUrl(path), (mime) {
      if (!fileName.contains('.')) {
        fileName = '${fileName.split('.').first}${_extensions[mime] ?? '.pdf'}';
      }
      return '${targetDir.path}/$fileName';
    });

    await OpenFilex.open(file.path);
    return null;
  } catch (e) {
    return messageFor(e, fallback: 'Could not download the file. Please try again.');
  }
}
