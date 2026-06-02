import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../data/datasources/order_remote_data_source.dart';
import '../../domain/entities/order.dart';

/// Provider for tracking order with real-time updates
class TrackOrderProvider extends ChangeNotifier {
  TrackOrderProvider(this._orderRemoteDataSource);

  final OrderRemoteDataSource _orderRemoteDataSource;

  bool _isLoading = false;
  Failure? _error;
  Order? _order;
  Timer? _pollingTimer;

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  Order? get order => _order;

  /// Start tracking order with polling every 5 seconds
  Future<void> startTracking(int orderId) async {
    // Load initial data
    await _fetchOrder(orderId);

    // Start polling every 5 seconds
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _fetchOrder(orderId),
    );
  }

  /// Fetch order data
  Future<void> _fetchOrder(int orderId) async {
    try {
      _error = null;

      // Don't show loading on refresh (only on initial load)
      if (_order == null) {
        _isLoading = true;
        notifyListeners();
      }

      final orderModel = await _orderRemoteDataSource.getOrderById(orderId);
      _order = orderModel;
      _isLoading = false;
      _error = null;

      notifyListeners();
    } catch (e) {
      _error = ServerFailure(message: 'Failed to fetch order: ${e.toString()}');
      _isLoading = false;
      notifyListeners();

      if (kDebugMode) {
        print('❌ Error fetching order: $e');
      }
    }
  }

  /// Stop polling when leaving the page
  void stopTracking() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  @override
  void dispose() {
    stopTracking();
    super.dispose();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Manual refresh
  Future<void> refresh(int orderId) async {
    await _fetchOrder(orderId);
  }
}
