import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  final imagePath = 'assets/images/logo.png';
  final outPath = 'assets/images/logo_splash.png';

  final bytes = File(imagePath).readAsBytesSync();
  final image = img.decodeImage(bytes);

  if (image == null) {
    print('Failed to decode image');
    return;
  }

  // Create a new image that is 2x the size (gives a lot of padding)
  final newWidth = (image.width * 2).toInt();
  final newHeight = (image.height * 2).toInt();

  // Create empty transparent image
  final newImage = img.Image(width: newWidth, height: newHeight, numChannels: 4);

  // Calculate position to draw the original image in the center
  final dstX = (newWidth - image.width) ~/ 2;
  final dstY = (newHeight - image.height) ~/ 2;

  // Draw original onto new
  img.compositeImage(newImage, image, dstX: dstX, dstY: dstY);

  // Save it
  File(outPath).writeAsBytesSync(img.encodePng(newImage));
  print('Saved scaled image to $outPath');
}
