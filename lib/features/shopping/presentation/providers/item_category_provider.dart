import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/item_category.dart';
import '../../domain/usecases/get_all_item_categories.dart';

/// Provider for item categories
class ItemCategoryProvider extends ChangeNotifier {
  ItemCategoryProvider(this._getAllItemCategories);

  final GetAllItemCategories _getAllItemCategories;

  bool _isLoading = false;
  Failure? _error;
  List<ItemCategory> _categories = [];

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  List<ItemCategory> get categories => _categories;

  Future<void> loadCategories({
    int page = 1,
    int limit = 10,
    bool? status,
    String? sortBy,
    String? sortOrder,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getAllItemCategories(
      page: page,
      limit: limit,
      status: status,
      sortBy: sortBy,
      sortOrder: sortOrder,
    );

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (categories) {
        _categories = categories;
        _isLoading = false;
      },
    );

    notifyListeners();
  }
}

