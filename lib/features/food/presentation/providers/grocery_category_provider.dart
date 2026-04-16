import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/grocery_category.dart';
import '../../domain/usecases/get_grocery_categories.dart';

/// Provider for grocery categories
class GroceryCategoryProvider extends ChangeNotifier {
  GroceryCategoryProvider(this._getGroceryCategories);

  final GetGroceryCategories _getGroceryCategories;

  bool _isLoading = false;
  Failure? _error;
  List<GroceryCategory> _categories = [];

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  List<GroceryCategory> get categories => _categories;

  Future<void> loadGroceryCategories({int page = 1, int limit = 10}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getGroceryCategories(page: page, limit: limit);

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

