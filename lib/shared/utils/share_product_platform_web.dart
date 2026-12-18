import 'dart:convert';

import 'package:share_plus/share_plus.dart';

Future<void> shareProduct({
  required String text,
  required String imagePath,
}) async {
  if (!imagePath.startsWith('data:image/') || !imagePath.contains(',')) {
    await SharePlus.instance.share(ShareParams(text: text));
    return;
  }
  try {
    final bytes = base64Decode(imagePath.substring(imagePath.indexOf(',') + 1));
    final file = XFile.fromData(
      bytes,
      name: 'product-image.jpg',
      mimeType: 'image/jpeg',
    );
    await SharePlus.instance.share(ShareParams(text: text, files: [file]));
  } on FormatException {
    await SharePlus.instance.share(ShareParams(text: text));
  }
}
