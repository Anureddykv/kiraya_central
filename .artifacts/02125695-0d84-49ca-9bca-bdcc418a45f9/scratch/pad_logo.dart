import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  final file = File('assets/brand/logo_dark.png');
  if (!file.existsSync()) {
    print('Logo file not found');
    return;
  }
  final original = img.decodeImage(file.readAsBytesSync());
  if (original == null) {
    print('Failed to decode logo');
    return;
  }

  const canvasSize = 512;
  const logoSize = 240;
  const padding = (canvasSize - logoSize) ~/ 2;

  final resized = img.copyResize(original, width: logoSize, height: logoSize);
  final canvas = img.Image(width: canvasSize, height: canvasSize);

  img.fill(canvas, color: img.ColorRgba8(255, 255, 255, 255));

  img.compositeImage(canvas, resized, dstX: padding, dstY: padding);

  File('assets/brand/logo_centered.png').writeAsBytesSync(img.encodePng(canvas));
  print('Successfully generated white background padded logo_centered.png');
}
