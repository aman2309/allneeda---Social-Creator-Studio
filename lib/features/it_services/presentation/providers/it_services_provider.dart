import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/it_service.dart';
import '../../domain/usecases/get_it_services.dart';

/// Provider for IT services
class ItServicesProvider extends ChangeNotifier {
  ItServicesProvider(this._getItServices);

  final GetItServices _getItServices;

  bool _isLoading = false;
  Failure? _error;
  List<ItService> _itServices = [];

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  List<ItService> get itServices => _itServices;

  Future<void> loadItServices() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getItServices();

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (services) {
        _itServices = services;
        _isLoading = false;
      },
    );

    notifyListeners();
  }
}

