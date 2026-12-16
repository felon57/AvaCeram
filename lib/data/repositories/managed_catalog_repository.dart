import 'dart:typed_data';

import '../../core/errors/app_result.dart';
import '../../domain/models/product.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../domain/repositories/image_repository.dart';
import 'product_store.dart';

class ManagedCatalogRepository implements CatalogRepository {
  ManagedCatalogRepository({
    required ProductStore productStore,
    required ImageRepository imageStorage,
  }) : _productStore = productStore,
       _imageStorage = imageStorage;

  final ProductStore _productStore;
  final ImageRepository _imageStorage;

  @override
  Future<AppResult<List<Product>>> getAll() => _productStore.getAll();

  @override
  Future<AppResult<Product?>> getById(int id) => _productStore.getById(id);

  @override
  Future<AppResult<Product>> create(
    Product product, {
    required String imageSourcePath,
    Uint8List? imageBytes,
    String? imageMimeType,
  }) async {
    final storedImage = await _imageStorage.storeImage(
      imageSourcePath,
      bytes: imageBytes,
      mimeType: imageMimeType,
    );
    late final String imagePath;
    switch (storedImage) {
      case AppFailure<String>(:final error):
        return AppFailure(error);
      case AppSuccess<String>(:final value):
        imagePath = value;
    }
    final result = await _productStore.insert(
      product.copyWith(imagePath: imagePath),
    );
    switch (result) {
      case AppFailure<Product>(:final error):
        final cleanup = await _imageStorage.deleteImage(imagePath);
        if (cleanup case AppFailure<void>(error: final cleanupError)) {
          return AppFailure(
            AppError(
              code: cleanupError.code,
              messageKey: 'catalog.save_failed_image_cleanup_failed',
              field: cleanupError.messageKey,
              cause: error,
            ),
          );
        }
        return AppFailure(error);
      case AppSuccess<Product>():
        return result;
    }
  }

  @override
  Future<AppResult<Product>> update(
    Product product, {
    String? imageSourcePath,
    Uint8List? imageBytes,
    String? imageMimeType,
  }) async {
    if (imageSourcePath == null) {
      final updated = product.copyWith(updatedAt: DateTime.now().toUtc());
      final result = await _productStore.update(updated);
      switch (result) {
        case AppFailure<void>(:final error):
          return AppFailure(error);
        case AppSuccess<void>():
          return AppSuccess(updated);
      }
    }

    final id = product.id;
    if (id == null) {
      return const AppFailure(
        AppError(
          code: AppErrorCode.validation,
          messageKey: 'catalog.product_id_required',
          field: 'id',
        ),
      );
    }
    final currentResult = await _productStore.getById(id);
    late final Product? current;
    switch (currentResult) {
      case AppFailure<Product?>(:final error):
        return AppFailure(error);
      case AppSuccess<Product?>(:final value):
        current = value;
    }
    if (current == null) {
      return const AppFailure(
        AppError(
          code: AppErrorCode.notFound,
          messageKey: 'catalog.product_not_found',
        ),
      );
    }

    final storedImage = await _imageStorage.storeImage(
      imageSourcePath,
      bytes: imageBytes,
      mimeType: imageMimeType,
    );
    late final String imagePath;
    switch (storedImage) {
      case AppFailure<String>(:final error):
        return AppFailure(error);
      case AppSuccess<String>(:final value):
        imagePath = value;
    }
    final updated = product.copyWith(
      imagePath: imagePath,
      updatedAt: DateTime.now().toUtc(),
    );
    final result = await _productStore.update(updated);
    switch (result) {
      case AppFailure<void>(:final error):
        final cleanup = await _imageStorage.deleteImage(imagePath);
        if (cleanup case AppFailure<void>(error: final cleanupError)) {
          return AppFailure(
            AppError(
              code: cleanupError.code,
              messageKey: 'catalog.update_failed_image_cleanup_failed',
              field: error.messageKey,
              cause: cleanupError,
            ),
          );
        }
        return AppFailure(error);
      case AppSuccess<void>():
        final warnings = await _deleteIfUnreferenced(current.imagePath);
        return AppSuccess(updated, warnings: warnings);
    }
  }

  @override
  Future<AppResult<void>> delete(int id) async {
    final currentResult = await _productStore.getById(id);
    late final Product? product;
    switch (currentResult) {
      case AppFailure<Product?>(:final error):
        return AppFailure(error);
      case AppSuccess<Product?>(:final value):
        product = value;
    }
    if (product == null) {
      return const AppFailure(
        AppError(
          code: AppErrorCode.notFound,
          messageKey: 'catalog.product_not_found',
        ),
      );
    }

    final result = await _productStore.delete(id);
    switch (result) {
      case AppFailure<void>(:final error):
        return AppFailure(error);
      case AppSuccess<void>():
        final warnings = await _deleteIfUnreferenced(product.imagePath);
        return AppSuccess(null, warnings: warnings);
    }
  }

  Future<List<AppError>> _deleteIfUnreferenced(String imagePath) async {
    final references = await _productStore.hasImageReference(imagePath);
    switch (references) {
      case AppFailure<bool>(:final error):
        return [error];
      case AppSuccess<bool>(:final value):
        if (value) {
          return const [];
        }
    }

    final deletion = await _imageStorage.deleteImage(imagePath);
    switch (deletion) {
      case AppFailure<void>(:final error):
        return [error];
      case AppSuccess<void>():
        return const [];
    }
  }
}
