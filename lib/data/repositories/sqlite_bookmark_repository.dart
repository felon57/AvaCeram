import 'package:sqflite/sqflite.dart';

import '../../core/errors/app_result.dart';
import '../../domain/repositories/bookmark_repository.dart';
import '../database/app_database.dart';

class SqliteBookmarkRepository implements BookmarkRepository {
  SqliteBookmarkRepository(this._database);

  final AppDatabase _database;

  @override
  Future<AppResult<Set<int>>> getProductIds() async {
    try {
      final db = await _database.database;
      final rows = await db.query('bookmarks', columns: ['product_id']);
      return AppSuccess(rows.map((row) => row['product_id']! as int).toSet());
    } on DatabaseException {
      return const AppFailure(
        AppError(
          code: AppErrorCode.storage,
          messageKey: 'bookmark.read_failed',
        ),
      );
    }
  }

  @override
  Future<AppResult<void>> clearAll() async {
    try {
      final db = await _database.database;
      await db.delete('bookmarks');
      return const AppSuccess(null);
    } on DatabaseException {
      return const AppFailure(
        AppError(
          code: AppErrorCode.storage,
          messageKey: 'bookmark.update_failed',
        ),
      );
    }
  }

  @override
  Future<AppResult<void>> setBookmarked(int productId, bool bookmarked) async {
    try {
      final db = await _database.database;
      return await db.transaction((transaction) async {
        if (bookmarked) {
          final products = await transaction.query(
            'products',
            columns: ['id'],
            where: 'id = ?',
            whereArgs: [productId],
            limit: 1,
          );
          if (products.isEmpty) {
            return const AppFailure(
              AppError(
                code: AppErrorCode.notFound,
                messageKey: 'bookmark.product_not_found',
              ),
            );
          }
          await transaction.insert('bookmarks', {
            'product_id': productId,
            'created_at': DateTime.now().toUtc().millisecondsSinceEpoch,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        } else {
          await transaction.delete(
            'bookmarks',
            where: 'product_id = ?',
            whereArgs: [productId],
          );
        }
        return const AppSuccess(null);
      });
    } on DatabaseException {
      return const AppFailure(
        AppError(
          code: AppErrorCode.storage,
          messageKey: 'bookmark.update_failed',
        ),
      );
    }
  }
}
