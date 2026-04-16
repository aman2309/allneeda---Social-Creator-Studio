import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/food_item.dart';
import '../../domain/usecases/get_food_items.dart';

/// Provider for food items
class FoodProvider extends ChangeNotifier {
  FoodProvider(this._getFoodItems);

  final GetFoodItems _getFoodItems;

  bool _isLoading = false;
  Failure? _error;
  List<FoodItem> _foodItems = [];

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  List<FoodItem> get foodItems => _foodItems;

  Future<void> loadFoodItems() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getFoodItems();

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (items) {
        _foodItems = items;
        _isLoading = false;
      },
    );

    notifyListeners();
  }
}

