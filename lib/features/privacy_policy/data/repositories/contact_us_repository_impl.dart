import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/contact_us.dart';
import '../../domain/repositories/contact_us_repository.dart';
import '../datasources/contact_us_remote_data_source.dart';

/// Contact Us repository implementation
class ContactUsRepositoryImpl implements ContactUsRepository {
  ContactUsRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final ContactUsRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, List<ContactUs>>> getContactUs({
    int page = 1,
    int limit = 10,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final contactUs = await remoteDataSource.getContactUs(
          page: page,
          limit: limit,
        );
        return Right(contactUs);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(
          ServerFailure(message: e.message, statusCode: e.statusCode),
        );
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
