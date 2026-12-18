import '../../core/errors/app_result.dart';

abstract interface class BookmarkRepository {
  Future<AppResult<Set<int>>> getProductIds();

  Future<AppResult<void>> setBookmarked(int productId, bool bookmarked);

  Future<AppResult<void>> clearAll();
}
