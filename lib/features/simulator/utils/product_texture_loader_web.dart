import 'dart:convert';
import 'dart:typed_data';

Future<Uint8List?> loadProductTextureBytes(String imagePath) async {
  if (imagePath.isEmpty) {
    return null;
  }
  if (!imagePath.startsWith('data:image/')) {
    throw const FormatException('Unsupported local product image format.');
  }
  final separator = imagePath.indexOf(',');
  if (separator < 0) {
    throw const FormatException('Invalid local product image data.');
  }
  return Uint8List.fromList(base64Decode(imagePath.substring(separator + 1)));
}
