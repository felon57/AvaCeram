import 'dart:convert';
import 'dart:typed_data';

import '../../core/errors/app_result.dart';
import '../../domain/repositories/image_repository.dart';

class LocalImageStorage implements ImageRepository {
  const LocalImageStorage();

  @override
  Future<AppResult<String>> storeImage(
    String sourcePath, {
    Uint8List? bytes,
    String? mimeType,
  }) async {
    if (bytes == null || bytes.isEmpty) {
      return const AppFailure(
        AppError(
          code: AppErrorCode.image,
          messageKey: 'image.source_missing',
          field: 'imagePath',
        ),
      );
    }

    final normalizedMimeType =
        mimeType == null ||
            !RegExp(r'^image/[a-zA-Z0-9.+-]+$').hasMatch(mimeType)
        ? 'image/jpeg'
        : mimeType;
    return AppSuccess('data:$normalizedMimeType;base64,${base64Encode(bytes)}');
  }

  @override
  Future<AppResult<void>> deleteImage(String imagePath) async {
    return const AppSuccess(null);
  }

  @override
  Future<AppResult<bool>> imageExists(String imagePath) async {
    final isStoredImage =
        imagePath.startsWith('data:image/') && imagePath.contains(';base64,');
    return AppSuccess(isStoredImage);
  }
}
