import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/repositories/payment_method_repository.dart';
import '../datasources/payment_method_remote_data_source.dart';

/// Payment method repository implementation
class PaymentMethodRepositoryImpl implements PaymentMethodRepository {
  PaymentMethodRepositoryImpl(
    this._remoteDataSource,
    this._networkInfo,
  );

  final PaymentMethodRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  @override
  Future<Either<Failure, List<PaymentMethod>>> getPaymentMethodsByAuth({
    int page = 1,
    int limit = 10,
  }) async {
    if (await _networkInfo.isConnected) {
      try {
        final paymentMethods =
            await _remoteDataSource.getPaymentMethodsByAuth(
          page: page,
          limit: limit,
        );
        return Right(paymentMethods);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(
          message: e.message,
          statusCode: e.statusCode,
        ));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(const NetworkFailure(
        message: 'No internet connection',
      ));
    }
  }
}

