import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities_stripe/stripe_payment_intent.dart';
import '../../domain/repositories/stripe_payment_repository.dart';
import '../datasources/stripe_payment_remote_data_source.dart';

/// Stripe payment repository implementation
class StripePaymentRepositoryImpl implements StripePaymentRepository {
  StripePaymentRepositoryImpl(this._remoteDataSource);

  final StripePaymentRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, StripePaymentIntentResponse>> createPaymentIntent({
    required double amount,
    required String currency,
    required String customerEmail,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final response = await _remoteDataSource.createPaymentIntent(
        amount: amount,
        currency: currency,
        customerEmail: customerEmail,
        metadata: metadata,
      );
      return Right(response);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(message: e.message, statusCode: e.statusCode),
      );
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } catch (e) {
      return Left(
        ServerFailure(message: 'Unexpected error: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, StripeConfirmPaymentIntentResponse>>
      confirmPaymentIntent({
    required String paymentIntentId,
    required String paymentMethodId,
  }) async {
    try {
      final response = await _remoteDataSource.confirmPaymentIntent(
        paymentIntentId: paymentIntentId,
        paymentMethodId: paymentMethodId,
      );
      return Right(response);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(message: e.message, statusCode: e.statusCode),
      );
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } catch (e) {
      return Left(
        ServerFailure(message: 'Unexpected error: ${e.toString()}'),
      );
    }
  }
}

