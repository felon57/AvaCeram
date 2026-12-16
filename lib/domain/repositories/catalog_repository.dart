import 'dart:typed_data';

import '../../core/errors/app_result.dart';
import '../models/product.dart';

abstract interface class CatalogRepository {
  Future<AppResult<List<Product>>> getAll();

  Future<AppResult<Product?>> getById(int id);

  Future<AppResult<Product>> create(
    Product product, {
    required String imageSourcePath,
    Uint8List? imageBytes,
    String? imageMimeType,
  });

  Future<AppResult<Product>> update(
    Product product, {
    String? imageSourcePath,
    Uint8List? imageBytes,
    String? imageMimeType,
  });

  Future<AppResult<void>> delete(int id);
}
