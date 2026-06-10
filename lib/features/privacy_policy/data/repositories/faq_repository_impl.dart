import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/faq.dart';
import '../../domain/repositories/faq_repository.dart';
import '../datasources/faq_remote_data_source.dart';

/// FAQ repository implementation
class FaqRepositoryImpl implements FaqRepository {
  FaqRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final FaqRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, List<Faq>>> getFaqs({
    int page = 1,
    int limit = 10,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final faqs = await remoteDataSource.getFaqs(
          page: page,
          limit: limit,
        );
        return Right(faqs);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(
            message: e.message, statusCode: e.statusCode));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }
}

