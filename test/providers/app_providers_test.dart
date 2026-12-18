import 'dart:typed_data';

import 'package:ava_ceram/core/errors/app_result.dart';
import 'package:ava_ceram/core/providers/app_providers.dart';
import 'package:ava_ceram/core/providers/bookmark_provider.dart';
import 'package:ava_ceram/core/providers/catalog_provider.dart';
import 'package:ava_ceram/domain/models/product.dart';
import 'package:ava_ceram/domain/repositories/bookmark_repository.dart';
import 'package:ava_ceram/domain/repositories/catalog_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('features share one catalog and bookmark provider', (
    tester,
  ) async {
    final catalog = _MemoryCatalogRepository([_product()]);
    final bookmarks = _MemoryBookmarkRepository({1});
    final observedCatalogProviders = <CatalogProvider>[];
    final observedBookmarkProviders = <BookmarkProvider>[];

    Widget featureProbe(String name) {
      return Builder(
        builder: (context) {
          observedCatalogProviders.add(context.watch<CatalogProvider>());
          observedBookmarkProviders.add(context.watch<BookmarkProvider>());
          return Text(name);
        },
      );
    }

    await tester.pumpWidget(
      AppProviders(
        catalogRepository: catalog,
        bookmarkRepository: bookmarks,
        child: MaterialApp(
          home: Column(
            children: [
              featureProbe('exhibition'),
              featureProbe('management'),
              featureProbe('calculation'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(observedCatalogProviders, isNotEmpty);
    expect(
      observedCatalogProviders.every(
        (provider) => identical(provider, observedCatalogProviders.first),
      ),
      isTrue,
    );
    expect(
      observedBookmarkProviders.every(
        (provider) => identical(provider, observedBookmarkProviders.first),
      ),
      isTrue,
    );

    final result = await observedCatalogProviders.first.delete(1);
    expect(result, isA<AppSuccess<void>>());
    await tester.pumpAndSettle();

    expect(observedBookmarkProviders.first.productIds, isEmpty);

    await bookmarks.setBookmarked(1, false);
    final bookmarked = await observedBookmarkProviders.first.setBookmarked(
      2,
      true,
    );
    expect(bookmarked, isA<AppSuccess<void>>());
    await observedBookmarkProviders.first.load();
    expect(observedBookmarkProviders.first.productIds, {2});
  });
}

Product _product() {
  return Product(
    id: 1,
    name: 'Tile',
    category: 'نما',
    widthCm: 60,
    heightCm: 120,
    pricePerSquareMeterToman: 100000,
    brand: 'Ava',
    faces: 4,
    surfaceType: 'مات',
    colorName: 'سفید',
    colorHex: '#FFFFFF',
    imagePath: '/images/tile.jpg',
  );
}

class _MemoryCatalogRepository implements CatalogRepository {
  _MemoryCatalogRepository(this._products);

  final List<Product> _products;

  @override
  Future<AppResult<List<Product>>> getAll() async =>
      AppSuccess(List.of(_products));

  @override
  Future<AppResult<Product?>> getById(int id) async {
    for (final product in _products) {
      if (product.id == id) {
        return AppSuccess(product);
      }
    }
    return const AppSuccess(null);
  }

  @override
  Future<AppResult<Product>> create(
    Product product, {
    required String imageSourcePath,
    Uint8List? imageBytes,
    String? imageMimeType,
  }) async {
    final saved = product.copyWith(
      id: _products.length + 1,
      imagePath: imageSourcePath,
    );
    _products.add(saved);
    return AppSuccess(saved);
  }

  @override
  Future<AppResult<Product>> update(
    Product product, {
    String? imageSourcePath,
    Uint8List? imageBytes,
    String? imageMimeType,
  }) async {
    final index = _products.indexWhere((item) => item.id == product.id);
    if (index < 0) {
      return const AppFailure(
        AppError(
          code: AppErrorCode.notFound,
          messageKey: 'catalog.product_not_found',
        ),
      );
    }
    _products[index] = product;
    return AppSuccess(product);
  }

  @override
  Future<AppResult<void>> delete(int id) async {
    _products.removeWhere((product) => product.id == id);
    return const AppSuccess(null);
  }
}

class _MemoryBookmarkRepository implements BookmarkRepository {
  _MemoryBookmarkRepository(this._productIds);

  final Set<int> _productIds;

  @override
  Future<AppResult<Set<int>>> getProductIds() async =>
      AppSuccess(Set.of(_productIds));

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
