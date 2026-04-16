import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/payment_method.dart';

/// Repository interface for payment methods
abstract class PaymentMethodRepository {
  Future<Either<Failure, List<PaymentMethod>>> getPaymentMethodsByAuth({
    int page = 1,
    int limit = 10,
  });
}

