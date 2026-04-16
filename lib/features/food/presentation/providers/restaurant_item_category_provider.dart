import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/restaurant_item_category.dart';
import '../../domain/usecases/get_restaurant_item_categories.dart';
import '../../domain/usecases/get_restaurant_item_category_by_id.dart';

/// Provider for restaurant item categories
class RestaurantItemCategoryProvider extends ChangeNotifier {
  RestaurantItemCategoryProvider(
    this._getRestaurantItemCategories,
    this._getRestaurantItemCategoryById,
  );

  final GetRestaurantItemCategories _getRestaurantItemCategories;
  final GetRestaurantItemCategoryById _getRestaurantItemCategoryById;

  bool _isLoading = false;
  Failure? _error;
  List<RestaurantItemCategory> _categories = [];

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  List<RestaurantItemCategory> get categories => _categories;

  Future<void> loadCategories({int page = 1, int limit = 20}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getRestaurantItemCategories(
      page: page,
      limit: limit,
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

  Future<RestaurantItemCategory?> getCategoryById(int categoryId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getRestaurantItemCategoryById(categoryId);

    RestaurantItemCategory? category;
    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (fetchedCategory) {
        category = fetchedCategory;
        _isLoading = false;
      },
    );

    notifyListeners();
    return category;
  }
}

