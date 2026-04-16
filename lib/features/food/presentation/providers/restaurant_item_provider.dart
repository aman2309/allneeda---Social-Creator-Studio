import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/restaurant_item.dart';
import '../../domain/usecases/filter_restaurant_items.dart';
import '../../domain/usecases/get_restaurant_items_by_category.dart';
import '../../domain/usecases/search_restaurant_items.dart';

/// Provider for restaurant items
class RestaurantItemProvider extends ChangeNotifier {
  RestaurantItemProvider(
    this._getRestaurantItemsByCategory,
    this._searchRestaurantItems,
    this._filterRestaurantItems,
  );

  final GetRestaurantItemsByCategory _getRestaurantItemsByCategory;
  final SearchRestaurantItems _searchRestaurantItems;
  final FilterRestaurantItems _filterRestaurantItems;

  bool _isLoading = false;
  Failure? _error;
  List<RestaurantItem> _items = [];
  int? _currentCategoryId;

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  List<RestaurantItem> get items => _items;
  int? get currentCategoryId => _currentCategoryId;

  Future<void> loadItemsByCategory({
    required int categoryId,
    int page = 1,
    int limit = 10,
    int? rating,
    String? deliveryTime,
    double? unitPrice,
  }) async {
    _isLoading = true;
    _error = null;
    _currentCategoryId = categoryId;
    notifyListeners();

    final result = await _getRestaurantItemsByCategory(
      categoryId: categoryId,
      page: page,
      limit: limit,
      rating: rating,
      deliveryTime: deliveryTime,
      unitPrice: unitPrice,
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
    _currentCategoryId = null;
    _error = null;
    notifyListeners();
  }

  Future<void> searchItems({
    required String searchQuery,
    int page = 1,
    int limit = 10,
  }) async {
    // Don't search if query is empty
    if (searchQuery.trim().isEmpty) {
      _items = [];
      _currentCategoryId = null;
      _error = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    _currentCategoryId = null; // Clear category ID when searching
    notifyListeners();

    final result = await _searchRestaurantItems(
      searchQuery: searchQuery,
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

  Future<void> filterItems({
    int? minRating,
    int? maxPrice,
    bool? deliveryUnder30,
    String? sortOrder,
    String? itemType,
    int page = 1,
    int limit = 10,
  }) async {
    _isLoading = true;
    _error = null;
    _currentCategoryId = null; // Clear category ID when filtering
    notifyListeners();

    final result = await _filterRestaurantItems(
      minRating: minRating,
      maxPrice: maxPrice,
      deliveryUnder30: deliveryUnder30,
      sortOrder: sortOrder,
      itemType: itemType,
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
}

