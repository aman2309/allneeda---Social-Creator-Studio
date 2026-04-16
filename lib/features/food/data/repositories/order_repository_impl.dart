import 'package:dartz/dartz.dart' hide Order;

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_remote_data_source.dart';

/// Order repository implementation
class OrderRepositoryImpl implements OrderRepository {
  OrderRepositoryImpl(this._remoteDataSource);

  final OrderRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<Order>>> getOrdersByAuth({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _remoteDataSource.getOrdersByAuth(
        page: page,
        limit: limit,
      );
      return Right(response.data);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Order>>> getCompletedOrders({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _remoteDataSource.getCompletedOrders(
        page: page,
        limit: limit,
      );
      return Right(response.data);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Order>> createOrder({
    required int paymentMethodId,
    required int deliveryAddressId,
    required String orderType,
    required List<CartItem> products,
    int? applyDiscountId,
    String orderTypeString = '',
    String cartType = 'Restaurant',
    int? transactionId,
  }) async {
    try {
      final order = await _remoteDataSource.createOrder(
        paymentMethodId: paymentMethodId,
        deliveryAddressId: deliveryAddressId,
        orderType: orderType,
        products: products,
        applyDiscountId: applyDiscountId,
        orderTypeString: orderTypeString,
        cartType: cartType,
        transactionId: transactionId,
      );
      return Right(order);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> processPayment({
    required int orderId,
    required int paymentMethodId,
    required double amount,
    required String referenceNumber,
    String? metadata,
    String transactionType = 'Order_Now_Payment',
    String status = 'completed',
  }) async {
    try {
      final result = await _remoteDataSource.processPayment(
        orderId: orderId,
        paymentMethodId: paymentMethodId,
        amount: amount,
        referenceNumber: referenceNumber,
        metadata: metadata,
        transactionType: transactionType,
        status: status,
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: ${e.toString()}'));
    }
  }
}
