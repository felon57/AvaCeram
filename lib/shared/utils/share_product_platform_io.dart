import 'package:share_plus/share_plus.dart';

Future<void> shareProduct({
  required String text,
  required String imagePath,
}) async {
  if (imagePath.isEmpty || imagePath.startsWith('data:image/')) {
    await SharePlus.instance.share(ShareParams(text: text));
    return;
  }
  await SharePlus.instance.share(
    ShareParams(text: text, files: [XFile(imagePath)]),
  );
}
