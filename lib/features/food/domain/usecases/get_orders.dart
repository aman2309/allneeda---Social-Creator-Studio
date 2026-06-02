import 'package:dartz/dartz.dart' hide Order;
import '../../../../core/error/failures.dart';
import '../entities/order.dart';
import '../repositories/order_repository.dart';

/// Parameters for getting orders
class GetOrdersParams {
  const GetOrdersParams({
    this.page = 1,
    this.limit = 10,
  });

  final int page;
  final int limit;
}

/// Use case to get orders by authentication
class GetOrders {
  GetOrders(this._repository);

  final OrderRepository _repository;

  Future<Either<Failure, List<Order>>> call(GetOrdersParams params) async {
    return await _repository.getOrdersByAuth(
      page: params.page,
      limit: params.limit,
    );
  }
}
