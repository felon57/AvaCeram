import 'dart:io';
import 'dart:typed_data';

Future<Uint8List?> loadProductTextureBytes(String imagePath) async {
  if (imagePath.isEmpty) {
    return null;
  }
  return File(imagePath).readAsBytes();
}
