import 'dart:typed_data';

import '../../core/errors/app_result.dart';

abstract interface class ImageRepository {
  Future<AppResult<String>> storeImage(
    String sourcePath, {
    Uint8List? bytes,
    String? mimeType,
  });

  Future<AppResult<void>> deleteImage(String imagePath);

  Future<AppResult<bool>> imageExists(String imagePath);
}
