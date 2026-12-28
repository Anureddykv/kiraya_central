import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';

/// A photo from the server. A missing or broken one shows a plain placeholder,
/// never a picture of some other home.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.headers,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  /// For a picture only its owner may see.
  final Map<String, String>? headers;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) return _placeholder(noPhoto: true);

    if (imageUrl.startsWith('/') || imageUrl.startsWith('file://')) {
      final filePath = imageUrl.startsWith('file://') ? imageUrl.replaceFirst('file://', '') : imageUrl;
      final file = File(filePath);
      if (file.existsSync()) {
        return Image.file(
          file,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, _, _) => _placeholder(noPhoto: true),
        );
      }
    }

    return Image.network(
      imageUrl,
      headers: headers,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => _placeholder(noPhoto: true),
      loadingBuilder: (_, child, progress) =>
          progress == null ? child : _placeholder(noPhoto: false),
    );
  }

  Widget _placeholder({required bool noPhoto}) => Container(
        width: width,
        height: height,
        color: AppColors.photoFallback,
        alignment: Alignment.center,
        child: noPhoto
            ? const Icon(Icons.home_outlined, size: 28, color: AppColors.muted)
            : const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
      );
}
