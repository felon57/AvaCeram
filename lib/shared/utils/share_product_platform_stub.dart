import 'package:share_plus/share_plus.dart';

Future<void> shareProduct({
  required String text,
  required String imagePath,
}) async {
  await SharePlus.instance.share(ShareParams(text: text));
}
