import 'dart:io';

import 'package:ava_ceram/core/errors/app_result.dart';
import 'package:ava_ceram/data/database/app_database.dart';
import 'package:ava_ceram/data/repositories/managed_catalog_repository.dart';
import 'package:ava_ceram/data/repositories/product_store.dart';
import 'package:ava_ceram/data/repositories/sqlite_bookmark_repository.dart';
import 'package:ava_ceram/data/repositories/sqlite_product_store.dart';
import 'package:ava_ceram/data/services/local_image_storage.dart';
import 'package:ava_ceram/domain/models/product.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late SqliteProductStore productStore;
  late SqliteBookmarkRepository bookmarkRepository;
  late LocalImageStorage imageStorage;
  late ManagedCatalogRepository catalogRepository;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('ava-ceram-test-');
    database = AppDatabase(
      databaseFactory: databaseFactoryFfi,
      databasePathProvider: () async => tempDirectory.path,
    );
    productStore = SqliteProductStore(database);
    bookmarkRepository = SqliteBookmarkRepository(database);
    imageStorage = LocalImageStorage(
      directoryProvider: () async => tempDirectory,
    );
    catalogRepository = ManagedCatalogRepository(
      productStore: productStore,
      imageStorage: imageStorage,
    );
  });

  tearDown(() async {
    await database.close();
    await tempDirectory.delete(recursive: true);
  });

  test(
    'persists products and bookmarks after reopening the database',
    () async {
      final product = _product(imagePath: 'selected.jpg');
      final saved = _success(
        await productStore.insert(product),
        'insert product',
      );
      _success(
        await bookmarkRepository.setBookmarked(saved.id!, true),
        'bookmark product',
      );

      await database.close();
      database = AppDatabase(
        databaseFactory: databaseFactoryFfi,
        databasePathProvider: () async => tempDirectory.path,
      );
      productStore = SqliteProductStore(database);
      bookmarkRepository = SqliteBookmarkRepository(database);

      final products = _success(await productStore.getAll(), 'read catalog');
      final bookmarks = _success(
        await bookmarkRepository.getProductIds(),
        'read bookmarks',
      );
      expect(products, hasLength(1));
      expect(products.single.name, product.name);
      expect(bookmarks, {saved.id});
    },
  );

  test(
    'bookmark writes are idempotent and product deletion cascades',
    () async {
      final product = _success(
        await productStore.insert(_product(imagePath: 'tile.jpg')),
        'insert product',
      );
      await bookmarkRepository.setBookmarked(product.id!, true);
      await bookmarkRepository.setBookmarked(product.id!, true);
      expect(
        _success(await bookmarkRepository.getProductIds(), 'read bookmarks'),
        {product.id},
      );

      _success(await productStore.delete(product.id!), 'delete product');
      expect(
        _success(await bookmarkRepository.getProductIds(), 'read bookmarks'),
        isEmpty,
      );
    },
  );

  test(
    'replacing an image updates all fields and deletes the old file after commit',
    () async {
      final oldSource = await _createImage(tempDirectory, 'old image');
      final newSource = await _createImage(tempDirectory, 'new image');
      final initial = _success(
        await catalogRepository.create(
          _product(imagePath: oldSource.path),
          imageSourcePath: oldSource.path,
        ),
        'create product',
      );
      final oldStoredPath = initial.imagePath;

      final updated = _success(
        await catalogRepository.update(
          initial.copyWith(
            name: 'Updated tile',
            widthCm: 90,
            pricePerSquareMeterToman: 125000,
          ),
          imageSourcePath: newSource.path,
        ),
        'replace product image',
      );

      expect(updated.name, 'Updated tile');
      expect(updated.widthCm, 90);
      expect(updated.pricePerSquareMeterToman, 125000);
      expect(await File(oldStoredPath).exists(), isFalse);
      expect(await File(updated.imagePath).readAsString(), 'new image');
      final stored = _success(
        await productStore.getById(updated.id!),
        'read updated product',
      )!;
      expect(stored.imagePath, updated.imagePath);
    },
  );

  test(
    'failed database update removes the staged image and preserves old data',
    () async {
      final oldSource = await _createImage(tempDirectory, 'old image');
      final newSource = await _createImage(tempDirectory, 'new image');
      final initial = _success(
        await catalogRepository.create(
          _product(imagePath: oldSource.path),
          imageSourcePath: oldSource.path,
        ),
        'create product',
      );
      final failingRepository = ManagedCatalogRepository(
        productStore: _FailingUpdateStore(productStore),
        imageStorage: imageStorage,
      );
      final before = await _storedImages(tempDirectory);

      final result = await failingRepository.update(
        initial.copyWith(name: 'Unsaved name'),
        imageSourcePath: newSource.path,
      );

      expect(result, isA<AppFailure<Product>>());
      expect(await File(initial.imagePath).exists(), isTrue);
      expect(await _storedImages(tempDirectory), before);
      final unchanged = _success(
        await productStore.getById(initial.id!),
        'read unchanged product',
      )!;
      expect(unchanged.name, initial.name);
    },
  );

  test(
    'deletes an image only when no remaining product references it',
    () async {
      final source = await _createImage(tempDirectory, 'shared image');
      final first = _success(
        await catalogRepository.create(
          _product(name: 'First', imagePath: source.path),
          imageSourcePath: source.path,
        ),
        'create first product',
      );
      final second = _success(
        await productStore.insert(
          _product(name: 'Second', imagePath: first.imagePath),
        ),
        'create second product',
      );

      _success(
        await catalogRepository.delete(first.id!),
        'delete first product',
      );
      expect(await File(first.imagePath).exists(), isTrue);
      expect(
        _success(await bookmarkRepository.getProductIds(), 'read bookmarks'),
        isEmpty,
      );

      _success(
        await catalogRepository.delete(second.id!),
        'delete second product',
      );
      expect(await File(first.imagePath).exists(), isFalse);
    },
  );

  test(
    'missing image can be detected without losing product metadata',
    () async {
      final result = _success(
        await productStore.insert(_product(imagePath: 'missing.jpg')),
        'insert product',
      );

      expect(
        _success(
          await imageStorage.imageExists(result.imagePath),
          'check image',
        ),
        isFalse,
      );
      expect(
        _success(await productStore.getById(result.id!), 'read product')?.name,
        result.name,
      );
    },
  );
}

Product _product({String name = 'Ceramic tile', required String imagePath}) {
  return Product(
    name: name,
    category: 'نما',
    widthCm: 60,
    heightCm: 120,
    pricePerSquareMeterToman: 100000,
    brand: 'Ava',
    faces: 4,
    surfaceType: 'مات',
    colorName: 'سفید',
    colorHex: '#FFFFFF',
    imagePath: imagePath,
  );
}

T _success<T>(AppResult<T> result, String action) {
  return switch (result) {
    AppSuccess<T>(:final value) => value,
    AppFailure<T>(:final error) => throw StateError(
      '$action failed: ${error.messageKey}',
    ),
  };
}

Future<File> _createImage(Directory directory, String contents) {
  final file = File(
    '${directory.path}${Platform.pathSeparator}source-${DateTime.now().microsecondsSinceEpoch}.jpg',
  );
  return file.writeAsString(contents);
}

Future<Set<String>> _storedImages(Directory directory) async {
  final imageDirectory = Directory(
    '${directory.path}${Platform.pathSeparator}ava_ceram${Platform.pathSeparator}images',
  );
  if (!await imageDirectory.exists()) {
    return {};
  }
  return (await imageDirectory.list().toList())
      .map((entity) => entity.path)
      .toSet();
}

class _FailingUpdateStore implements ProductStore {
  _FailingUpdateStore(this._delegate);

  final ProductStore _delegate;

  @override
  Future<AppResult<List<Product>>> getAll() => _delegate.getAll();

  @override
  Future<AppResult<Product?>> getById(int id) => _delegate.getById(id);

  @override
  Future<AppResult<Product>> insert(Product product) =>
      _delegate.insert(product);

  @override
  Future<AppResult<void>> update(Product product) async {
    return const AppFailure(
      AppError(code: AppErrorCode.storage, messageKey: 'test.update_failed'),
    );
  }

  @override
  Future<AppResult<void>> delete(int id) => _delegate.delete(id);

  @override
  Future<AppResult<bool>> hasImageReference(String imagePath) =>
      _delegate.hasImageReference(imagePath);
}
