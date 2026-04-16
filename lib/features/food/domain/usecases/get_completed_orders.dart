import 'package:dartz/dartz.dart' hide Order;
import '../../../../core/error/failures.dart';
import '../entities/order.dart';
import '../repositories/order_repository.dart';

/// Parameters for getting completed orders
class GetCompletedOrdersParams {
  const GetCompletedOrdersParams({
    this.page = 1,
    this.limit = 10,
  });

  final int page;
  final int limit;
}

/// Use case to get completed orders
class GetCompletedOrders {
  GetCompletedOrders(this._repository);

  final OrderRepository _repository;

  Future<Either<Failure, List<Order>>> call(GetCompletedOrdersParams params) async {
    return await _repository.getCompletedOrders(
      page: params.page,
      limit: params.limit,
    );
  }
}
