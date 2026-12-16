import 'package:sqflite/sqflite.dart';

import '../../core/errors/app_result.dart';
import '../../domain/models/product.dart';
import '../database/app_database.dart';
import 'product_store.dart';

class SqliteProductStore implements ProductStore {
  SqliteProductStore(this._database);

  final AppDatabase _database;

  @override
  Future<AppResult<List<Product>>> getAll() async {
    try {
      final db = await _database.database;
      final rows = await db.query('products', orderBy: 'name COLLATE NOCASE');
      return AppSuccess(rows.map(Product.fromDatabaseMap).toList());
    } on DatabaseException {
      return _storageFailure<List<Product>>('catalog.read_failed');
    }
  }

  @override
  Future<AppResult<Product?>> getById(int id) async {
    try {
      final db = await _database.database;
      final rows = await db.query(
        'products',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      return AppSuccess(
        rows.isEmpty ? null : Product.fromDatabaseMap(rows.single),
      );
    } on DatabaseException {
      return _storageFailure<Product?>('catalog.read_failed');
    }
  }

  @override
  Future<AppResult<Product>> insert(Product product) async {
    try {
      final db = await _database.database;
      final id = await db.transaction(
        (transaction) =>
            transaction.insert('products', product.toDatabaseMap()),
      );
      return AppSuccess(product.copyWith(id: id));
    } on DatabaseException {
      return _storageFailure<Product>('catalog.save_failed');
    }
  }

  @override
  Future<AppResult<void>> update(Product product) async {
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

    try {
      final db = await _database.database;
      final changed = await db.transaction(
        (transaction) => transaction.update(
          'products',
          product.toDatabaseMap(),
          where: 'id = ?',
          whereArgs: [id],
        ),
      );
      if (changed == 0) {
        return const AppFailure(
          AppError(
            code: AppErrorCode.notFound,
            messageKey: 'catalog.product_not_found',
          ),
        );
      }
      return const AppSuccess(null);
    } on DatabaseException {
      return _storageFailure<void>('catalog.update_failed');
    }
  }

  @override
  Future<AppResult<void>> delete(int id) async {
    try {
      final db = await _database.database;
      final deleted = await db.transaction(
        (transaction) =>
            transaction.delete('products', where: 'id = ?', whereArgs: [id]),
      );
      if (deleted == 0) {
        return const AppFailure(
          AppError(
            code: AppErrorCode.notFound,
            messageKey: 'catalog.product_not_found',
          ),
        );
      }
      return const AppSuccess(null);
    } on DatabaseException {
      return _storageFailure<void>('catalog.delete_failed');
    }
  }

  @override
  Future<AppResult<bool>> hasImageReference(String imagePath) async {
    try {
      final db = await _database.database;
      final rows = await db.rawQuery(
        'SELECT 1 FROM products WHERE image_path = ? LIMIT 1',
        [imagePath],
      );
      return AppSuccess(rows.isNotEmpty);
    } on DatabaseException {
      return _storageFailure<bool>('catalog.image_reference_check_failed');
    }
  }

  AppFailure<T> _storageFailure<T>(String messageKey) {
    return AppFailure(
      AppError(code: AppErrorCode.storage, messageKey: messageKey),
    );
  }
}
