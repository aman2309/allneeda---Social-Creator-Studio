import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/grocery_item.dart';
import '../../domain/usecases/get_grocery_items_by_category.dart';

/// Provider for grocery items
class GroceryItemProvider extends ChangeNotifier {
  GroceryItemProvider(this._getGroceryItemsByCategory);

  final GetGroceryItemsByCategory _getGroceryItemsByCategory;

  bool _isLoading = false;
  Failure? _error;
  List<GroceryItem> _items = [];
  int? _selectedCategoryId;

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  List<GroceryItem> get items => _items;
  int? get selectedCategoryId => _selectedCategoryId;

  Future<void> loadGroceryItemsByCategory({
    required int categoryId,
    int page = 1,
    int limit = 10,
  }) async {
    _isLoading = true;
    _error = null;
    _selectedCategoryId = categoryId;
    notifyListeners();

    final result = await _getGroceryItemsByCategory(
      categoryId: categoryId,
      page: page,
      limit: limit,
    );

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (items) {
        _items = items;
        _isLoading = false;
      },
    );

    notifyListeners();
  }

  void clearItems() {
    _items = [];
    _selectedCategoryId = null;
    _error = null;
    notifyListeners();
  }
}

