import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/influencer_application.dart';
import '../../domain/repositories/influencer_repository.dart';
import '../datasources/influencer_remote_data_source.dart';
import '../models/influencer_application_model.dart';

class InfluencerRepositoryImpl implements InfluencerRepository {
  InfluencerRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final InfluencerRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, InfluencerApplicationResponse>> createInfluencer(
    InfluencerApplication application,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final model = InfluencerApplicationModel(
          userId: application.userId,
          idVerificationType: application.idVerificationType,
          verificationIdImage: application.verificationIdImage,
          taxInformationType: application.taxInformationType,
          taxImage: application.taxImage,
          bankId: application.bankId,
          businessDocuments: application.businessDocuments
              .map(
                (doc) =>
                    BusinessDocumentModel(name: doc.name, image: doc.image),
              )
              .toList(),
          emozi: application.emozi,
          status: application.status,
        );

        final result = await remoteDataSource.createInfluencer(model);
        return Right(result);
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
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }
}
