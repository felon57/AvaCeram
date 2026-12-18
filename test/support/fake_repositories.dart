import 'dart:typed_data';

import 'package:ava_ceram/core/constants/app_theme.dart';
import 'package:ava_ceram/core/errors/app_result.dart';
import 'package:ava_ceram/core/providers/app_providers.dart';
import 'package:ava_ceram/domain/models/product.dart';
import 'package:ava_ceram/domain/repositories/bookmark_repository.dart';
import 'package:ava_ceram/domain/repositories/catalog_repository.dart';
import 'package:ava_ceram/app_shell.dart';
import 'package:flutter/material.dart';

Product sampleProduct({
  int id = 1,
  String name = 'محصول نمونه',
  int widthCm = 60,
  int heightCm = 120,
  int price = 10000,
  String colorName = 'سفید',
  String colorHex = '#F3EFE8',
  String surface = 'براق',
  String category = 'بین کابینتی',
  String imagePath = '',
}) => Product(
  id: id,
  name: name,
  category: category,
  widthCm: widthCm,
  heightCm: heightCm,
  pricePerSquareMeterToman: price,
  brand: 'آوا',
  faces: 4,
  surfaceType: surface,
  colorName: colorName,
  colorHex: colorHex,
  imagePath: imagePath,
);

class MemoryCatalogRepository implements CatalogRepository {
  MemoryCatalogRepository(this.products);

  final List<Product> products;
  int _nextId = 100;

  @override
  Future<AppResult<List<Product>>> getAll() async =>
      AppSuccess(List.unmodifiable(products));

  @override
  Future<AppResult<Product?>> getById(int id) async =>
      AppSuccess(products.where((product) => product.id == id).firstOrNull);

  @override
  Future<AppResult<Product>> create(
    Product product, {
    required String imageSourcePath,
    Uint8List? imageBytes,
    String? imageMimeType,
  }) async {
    final saved = product.copyWith(id: _nextId++);
    products.add(saved);
    return AppSuccess(saved);
  }

  @override
  Future<AppResult<Product>> update(
    Product product, {
    String? imageSourcePath,
    Uint8List? imageBytes,
    String? imageMimeType,
  }) async {
    final index = products.indexWhere((item) => item.id == product.id);
    if (index < 0) {
      return const AppFailure(
        AppError(
          code: AppErrorCode.notFound,
          messageKey: 'catalog.product_not_found',
        ),
      );
    }
    products[index] = product;
    return AppSuccess(product);
  }

  @override
  Future<AppResult<void>> delete(int id) async {
    products.removeWhere((product) => product.id == id);
    return const AppSuccess(null);
  }
}

class MemoryBookmarkRepository implements BookmarkRepository {
  MemoryBookmarkRepository([Set<int>? productIds])
    : _productIds = productIds ?? {};

  final Set<int> _productIds;
  Set<int> get productIds => Set.unmodifiable(_productIds);

  @override
  Future<AppResult<Set<int>>> getProductIds() async =>
      AppSuccess(Set.unmodifiable(_productIds));

  @override
  Future<AppResult<void>> clearAll() async {
    _productIds.clear();
    return const AppSuccess(null);
  }

  @override
  Future<AppResult<void>> setBookmarked(int productId, bool bookmarked) async {
    if (bookmarked) {
      _productIds.add(productId);
    } else {
      _productIds.remove(productId);
    }
    return const AppSuccess(null);
  }
}

Widget testApplication({
  required MemoryCatalogRepository catalog,
  required MemoryBookmarkRepository bookmarks,
}) => AppProviders(
  catalogRepository: catalog,
  bookmarkRepository: bookmarks,
  child: MaterialApp(theme: AppTheme.light(), home: const MainShell()),
);
