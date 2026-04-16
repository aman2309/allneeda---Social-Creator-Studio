import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/order.dart';
import '../../domain/usecases/get_orders.dart';
import '../../domain/usecases/get_completed_orders.dart';

/// Provider for order operations
class OrderProvider extends ChangeNotifier {
  OrderProvider(this._getOrders, this._getCompletedOrders);

  final GetOrders _getOrders;
  final GetCompletedOrders _getCompletedOrders;

  bool _isLoading = false;
  Failure? _error;
  List<Order> _orders = [];

  bool _isLoadingCompleted = false;
  Failure? _completedError;
  List<Order> _completedOrdersList = [];

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  List<Order> get orders => _orders;

  bool get isLoadingCompleted => _isLoadingCompleted;
  Failure? get completedError => _completedError;
  List<Order> get completedOrdersList => _completedOrdersList;

  /// Get orders filtered by status
  List<Order> getOrdersByStatus(String status) {
    return _orders.where((order) {
      final orderStatus = order.orderStatus.toLowerCase();
      final searchStatus = status.toLowerCase();
      return orderStatus.contains(searchStatus);
    }).toList();
  }

  /// Get ongoing orders (not completed or cancelled)
  List<Order> get ongoingOrders {
    return _orders.where((order) {
      final status = order.orderStatus.toLowerCase();
      return status != 'completed' && status != 'cancelled' && status != 'delivered';
    }).toList();
  }

  /// Get completed orders
  List<Order> get completedOrders {
    return _orders.where((order) {
      final status = order.orderStatus.toLowerCase();
      return status == 'completed' || status == 'delivered';
    }).toList();
  }

  /// Get orders filtered by service ID
  List<Order> getOrdersByServiceId(int serviceId) {
    return _orders.where((order) {
      return order.service?.serviceId == serviceId;
    }).toList();
  }

  /// Load orders
  Future<void> loadOrders({
    int page = 1,
    int limit = 10,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getOrders(
      GetOrdersParams(page: page, limit: limit),
    );

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (orders) {
        _orders = orders;
        _isLoading = false;
      },
    );

    notifyListeners();
  }

  /// Refresh orders
  Future<void> refreshOrders() async {
    await loadOrders();
  }

  /// Load completed orders
  Future<void> loadCompletedOrders({
    int page = 1,
    int limit = 10,
  }) async {
    _isLoadingCompleted = true;
    _completedError = null;
    notifyListeners();

    final result = await _getCompletedOrders(
      GetCompletedOrdersParams(page: page, limit: limit),
    );

    result.fold(
      (failure) {
        _completedError = failure;
        _isLoadingCompleted = false;
      },
      (orders) {
        _completedOrdersList = orders;
        _isLoadingCompleted = false;
      },
    );

    notifyListeners();
  }

  /// Refresh completed orders
  Future<void> refreshCompletedOrders() async {
    await loadCompletedOrders();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear completed orders error
  void clearCompletedError() {
    _completedError = null;
    notifyListeners();
  }
}
