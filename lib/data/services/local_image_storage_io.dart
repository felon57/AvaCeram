import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../../core/errors/app_result.dart';
import '../../domain/repositories/image_repository.dart';

class LocalImageStorage implements ImageRepository {
  LocalImageStorage({Future<Directory> Function()? directoryProvider})
    : _directoryProvider =
          directoryProvider ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directoryProvider;
  final Random _random = Random.secure();

  @override
  Future<AppResult<String>> storeImage(
    String sourcePath, {
    Uint8List? bytes,
    String? mimeType,
  }) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      return const AppFailure(
        AppError(
          code: AppErrorCode.image,
          messageKey: 'image.source_missing',
          field: 'imagePath',
        ),
      );
    }

    final Directory root;
    try {
      root = await _directoryProvider();
    } on FileSystemException {
      return const AppFailure(
        AppError(
          code: AppErrorCode.image,
          messageKey: 'image.storage_unavailable',
          field: 'imagePath',
        ),
      );
    }

    final imageDirectory = Directory(
      path.join(root.path, 'ava_ceram', 'images'),
    );
    final extension = path.extension(source.path);
    final fileName = _newFileName(extension);
    final stagingFile = File(path.join(imageDirectory.path, '.$fileName.tmp'));
    final storedFile = File(path.join(imageDirectory.path, fileName));

    try {
      await imageDirectory.create(recursive: true);
      if (bytes == null) {
        await source.copy(stagingFile.path);
      } else {
        await stagingFile.writeAsBytes(bytes, flush: true);
      }
      await stagingFile.rename(storedFile.path);
      return AppSuccess(storedFile.path);
    } on FileSystemException {
      final cleanup = await _deleteFileIfPresent(stagingFile);
      if (cleanup case AppFailure<void>(:final error)) {
        return AppFailure(
          AppError(
            code: AppErrorCode.image,
            messageKey: 'image.store_and_cleanup_failed',
            field: error.messageKey,
          ),
        );
      }
      return const AppFailure(
        AppError(
          code: AppErrorCode.image,
          messageKey: 'image.store_failed',
          field: 'imagePath',
        ),
      );
    }
  }

  @override
  Future<AppResult<void>> deleteImage(String imagePath) {
    return _deleteFileIfPresent(File(imagePath));
  }

  @override
  Future<AppResult<bool>> imageExists(String imagePath) async {
    try {
      return AppSuccess(await File(imagePath).exists());
    } on FileSystemException {
      return const AppFailure(
        AppError(
          code: AppErrorCode.image,
          messageKey: 'image.check_failed',
          field: 'imagePath',
        ),
      );
    }
  }

  Future<AppResult<void>> _deleteFileIfPresent(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
      return const AppSuccess(null);
    } on FileSystemException {
      return const AppFailure(
        AppError(
          code: AppErrorCode.image,
          messageKey: 'image.delete_failed',
          field: 'imagePath',
        ),
      );
    }
  }

  String _newFileName(String extension) {
    final nonce = _random.nextInt(1 << 32).toRadixString(16).padLeft(8, '0');
    return '${DateTime.now().microsecondsSinceEpoch}_$nonce$extension';
  }
}
