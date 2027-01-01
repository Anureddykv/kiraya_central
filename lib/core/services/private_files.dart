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

/// Downloads a file only its owner may see, then opens it in the phone's own
/// viewer. [name] gets its ending from the file's type when it has none.
/// Returns what went wrong, or null.
Future<String?> openPrivateFile(String path, {required String name}) async {
  if (path.trim().isEmpty) {
    return 'No file attached to this document or report.';
  }
  try {
    final folder = Directory('${(await getTemporaryDirectory()).path}/opened');
    // One at a time: private papers should not pile up on the phone.
    if (folder.existsSync()) folder.deleteSync(recursive: true);
    folder.createSync();
    // The name comes from whoever uploaded the file, so it must not carry a path.
    var file = '${folder.path}/${name.replaceAll(RegExp(r'[^\w.\- ]'), '_')}';
    await ApiClient.instance.download(fileUrl(path), (mime) {
      if (!name.contains('.')) file += _extensions[mime] ?? '';
      return file;
    });
    return switch ((await OpenFilex.open(file)).type) {
      ResultType.done => null,
      ResultType.noAppToOpen => 'This phone has no app that opens this kind of file.',
      _ => 'Could not open the file.',
    };
  } catch (e) {
    return messageFor(e, fallback: 'Could not open the file. Please try again.');
  }
}
