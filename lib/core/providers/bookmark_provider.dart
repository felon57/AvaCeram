import 'package:flutter/foundation.dart';

import '../../core/errors/app_result.dart';
import '../../domain/repositories/bookmark_repository.dart';

class BookmarkProvider extends ChangeNotifier {
  BookmarkProvider(this._repository);

  final BookmarkRepository _repository;
  Set<int> productIds = const {};
  AppError? error;
  bool isLoading = false;
  bool hasLoaded = false;

  Future<AppResult<void>> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    final result = await _repository.getProductIds();
    switch (result) {
      case AppFailure<Set<int>>(:final error):
        this.error = error;
        isLoading = false;
        notifyListeners();
        return AppFailure(error);
      case AppSuccess<Set<int>>(:final value, :final warnings):
        productIds = Set.unmodifiable(value);
        hasLoaded = true;
        isLoading = false;
        notifyListeners();
        return AppSuccess(null, warnings: warnings);
    }
  }

  Future<AppResult<void>> setBookmarked(int productId, bool bookmarked) async {
    final result = await _repository.setBookmarked(productId, bookmarked);
    switch (result) {
      case AppFailure<void>(:final error):
        this.error = error;
        notifyListeners();
        return AppFailure(error);
      case AppSuccess<void>(:final warnings):
        productIds = bookmarked
            ? Set.unmodifiable({...productIds, productId})
            : Set.unmodifiable({...productIds}..remove(productId));
        error = null;
        notifyListeners();
        return AppSuccess(null, warnings: warnings);
    }
  }

  Future<AppResult<void>> clearAll() async {
    final result = await _repository.clearAll();
    switch (result) {
      case AppFailure<void>(:final error):
        this.error = error;
        notifyListeners();
        return AppFailure(error);
      case AppSuccess<void>(:final warnings):
        productIds = const {};
        error = null;
        notifyListeners();
        return AppSuccess(null, warnings: warnings);
    }
  }

  bool isBookmarked(int productId) => productIds.contains(productId);

  void retainProductIds(Set<int> existingProductIds) {
    final retained = productIds.intersection(existingProductIds);
    if (retained.length != productIds.length) {
      productIds = Set.unmodifiable(retained);
      notifyListeners();
    }
  }
}
