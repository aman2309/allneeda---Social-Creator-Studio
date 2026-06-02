import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/shopping_item.dart';
import '../../domain/usecases/get_shopping_items.dart';
import '../../domain/usecases/get_items_by_category_id.dart';
import '../../domain/usecases/get_today_deals_items.dart';
import '../../domain/usecases/get_hot_deals_items.dart';

/// Provider for shopping items
class ShoppingProvider extends ChangeNotifier {
  ShoppingProvider(
    this._getShoppingItems,
    this._getItemsByCategoryId,
    this._getTodayDealsItems,
    this._getHotDealsItems,
  );

  final GetShoppingItems _getShoppingItems;
  final GetItemsByCategoryId _getItemsByCategoryId;
  final GetTodayDealsItems _getTodayDealsItems;
  final GetHotDealsItems _getHotDealsItems;

  bool _isLoading = false;
  Failure? _error;
  List<ShoppingItem> _shoppingItems = [];

  bool _isLoadingTodayDeals = false;
  Failure? _todayDealsError;
  List<ShoppingItem> _todayDealsItems = [];

  bool _isLoadingHotDeals = false;
  Failure? _hotDealsError;
  List<ShoppingItem> _hotDealsItems = [];

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  List<ShoppingItem> get shoppingItems => _shoppingItems;

  bool get isLoadingTodayDeals => _isLoadingTodayDeals;
  Failure? get todayDealsError => _todayDealsError;
  List<ShoppingItem> get todayDealsItems => _todayDealsItems;

  bool get isLoadingHotDeals => _isLoadingHotDeals;
  Failure? get hotDealsError => _hotDealsError;
  List<ShoppingItem> get hotDealsItems => _hotDealsItems;

  Future<void> loadShoppingItems() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getShoppingItems();

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (items) {
        _shoppingItems = items;
        _isLoading = false;
      },
    );

    notifyListeners();
  }

  Future<void> loadItemsByCategoryId({
    required int categoryId,
    int page = 1,
    int limit = 10,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getItemsByCategoryId(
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
        _shoppingItems = items;
        _isLoading = false;
      },
    );

    notifyListeners();
  }

  Future<void> loadTodayDealsItems({
    int page = 1,
    int limit = 10,
  }) async {
    _isLoadingTodayDeals = true;
    _todayDealsError = null;
    notifyListeners();

    final result = await _getTodayDealsItems(
      page: page,
      limit: limit,
    );

    result.fold(
      (failure) {
        _todayDealsError = failure;
        _isLoadingTodayDeals = false;
      },
      (items) {
        _todayDealsItems = items;
        _isLoadingTodayDeals = false;
      },
    );

    notifyListeners();
  }

  Future<void> loadHotDealsItems({
    int page = 1,
    int limit = 10,
  }) async {
    _isLoadingHotDeals = true;
    _hotDealsError = null;
    notifyListeners();

    final result = await _getHotDealsItems(
      page: page,
      limit: limit,
    );

    result.fold(
      (failure) {
        _hotDealsError = failure;
        _isLoadingHotDeals = false;
      },
      (items) {
        _hotDealsItems = items;
        _isLoadingHotDeals = false;
      },
    );

    notifyListeners();
  }
}

