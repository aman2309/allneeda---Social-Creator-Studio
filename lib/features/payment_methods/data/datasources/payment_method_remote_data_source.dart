import '../models/payment_method_model.dart';

/// Remote data source interface for payment methods
abstract class PaymentMethodRemoteDataSource {
  Future<List<PaymentMethodModel>> getPaymentMethodsByAuth({
    int page = 1,
    int limit = 10,
  });
}

