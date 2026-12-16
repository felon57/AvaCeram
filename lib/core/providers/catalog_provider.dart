import 'package:flutter/foundation.dart';

import '../../core/errors/app_result.dart';
import '../../domain/models/product.dart';
import '../../domain/repositories/catalog_repository.dart';

class CatalogProvider extends ChangeNotifier {
  CatalogProvider(this._repository, {required this.onProductsChanged});

  final CatalogRepository _repository;
  final void Function(Set<int> productIds) onProductsChanged;
  List<Product> products = const [];
  AppError? error;
  bool isLoading = false;
  bool hasLoaded = false;

  Future<AppResult<void>> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    final result = await _repository.getAll();
    switch (result) {
      case AppFailure<List<Product>>(:final error):
        this.error = error;
        isLoading = false;
        notifyListeners();
        return AppFailure(error);
      case AppSuccess<List<Product>>(:final value, :final warnings):
        products = List.unmodifiable(value);
        hasLoaded = true;
        onProductsChanged(
          value.map((product) => product.id).whereType<int>().toSet(),
        );
        isLoading = false;
        notifyListeners();
        return AppSuccess(null, warnings: warnings);
    }
  }

  Future<AppResult<Product>> create(
    Product product, {
    required String imageSourcePath,
    Uint8List? imageBytes,
    String? imageMimeType,
  }) async {
    final result = await _repository.create(
      product,
      imageSourcePath: imageSourcePath,
      imageBytes: imageBytes,
      imageMimeType: imageMimeType,
    );
    switch (result) {
      case AppFailure<Product>(:final error):
        return AppFailure(error);
      case AppSuccess<Product>(:final value, :final warnings):
        final refreshed = await load();
        if (refreshed case AppFailure<void>(:final error)) {
          return AppFailure(error);
        }
        return AppSuccess(value, warnings: warnings);
    }
  }

  Future<AppResult<Product>> update(
    Product product, {
    String? imageSourcePath,
    Uint8List? imageBytes,
    String? imageMimeType,
  }) async {
    final result = await _repository.update(
      product,
      imageSourcePath: imageSourcePath,
      imageBytes: imageBytes,
      imageMimeType: imageMimeType,
    );
    switch (result) {
      case AppFailure<Product>(:final error):
        return AppFailure(error);
      case AppSuccess<Product>(:final value, :final warnings):
        final refreshed = await load();
        if (refreshed case AppFailure<void>(:final error)) {
          return AppFailure(error);
        }
        return AppSuccess(value, warnings: warnings);
    }
  }

  Future<AppResult<void>> delete(int productId) async {
    final result = await _repository.delete(productId);
    switch (result) {
      case AppFailure<void>(:final error):
        return AppFailure(error);
      case AppSuccess<void>(:final warnings):
        final refreshed = await load();
        if (refreshed case AppFailure<void>(:final error)) {
          return AppFailure(error);
        }
        return AppSuccess(null, warnings: warnings);
    }
  }
}
