import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/dashboard_service.dart';
import '../../domain/usecases/get_services.dart';

/// Provider for dashboard services
class ServicesProvider extends ChangeNotifier {
  ServicesProvider(this._getServices);

  final GetServices _getServices;

  bool _isLoading = false;
  Failure? _error;
  List<DashboardService> _services = [];

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  List<DashboardService> get services => _services;

  Future<void> loadServices() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getServices();

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (items) {
        _services = items;
        _isLoading = false;
      },
    );

    notifyListeners();
  }
}


