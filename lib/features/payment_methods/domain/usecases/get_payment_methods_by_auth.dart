import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/payment_method.dart';
import '../repositories/payment_method_repository.dart';

/// Use case for getting payment methods by authenticated user
class GetPaymentMethodsByAuth {
  const GetPaymentMethodsByAuth(this.repository);

  final PaymentMethodRepository repository;

  Future<Either<Failure, List<PaymentMethod>>> call({
    int page = 1,
    int limit = 10,
  }) async {
    return await repository.getPaymentMethodsByAuth(
      page: page,
      limit: limit,
    );
  }
}

