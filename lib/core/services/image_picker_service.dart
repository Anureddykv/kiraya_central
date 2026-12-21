import 'package:image_picker/image_picker.dart';

/// Lets the user pick photos. Each is saved as a JPEG no wider than 2400px:
/// plenty for a listing, and well inside the server's 8 MB a photo.
Future<List<String>> pickPhotos() async {
  final picked = await ImagePicker().pickMultiImage(
    maxWidth: 2400,
    maxHeight: 2400,
    imageQuality: 85,
  );
  return [for (final photo in picked) photo.path];
}

/// Lets the user pick one video. Null when they back out.
Future<String?> pickVideo() async =>
    (await ImagePicker().pickVideo(source: ImageSource.gallery))?.path;
