import '../../core/errors/app_result.dart';
import '../../domain/models/product.dart';

abstract interface class ProductStore {
  Future<AppResult<List<Product>>> getAll();

  Future<AppResult<Product?>> getById(int id);

  Future<AppResult<Product>> insert(Product product);

  Future<AppResult<void>> update(Product product);

  Future<AppResult<void>> delete(int id);

  Future<AppResult<bool>> hasImageReference(String imagePath);
}
