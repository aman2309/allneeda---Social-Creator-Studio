import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/usecases/get_payment_methods_by_auth.dart';

/// Provider for payment methods
class PaymentMethodsProvider extends ChangeNotifier {
  PaymentMethodsProvider(this._getPaymentMethodsByAuth);

  final GetPaymentMethodsByAuth _getPaymentMethodsByAuth;

  bool _isLoading = false;
  Failure? _error;
  List<PaymentMethod> _paymentMethods = [];

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  List<PaymentMethod> get paymentMethods => _paymentMethods;

  Future<void> loadPaymentMethods({int page = 1, int limit = 10}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getPaymentMethodsByAuth(page: page, limit: limit);

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (methods) {
        _paymentMethods = methods;
        _isLoading = false;
      },
    );

    notifyListeners();
  }
}

