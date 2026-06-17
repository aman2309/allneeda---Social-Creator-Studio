import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/repositories/business_tag_repository.dart';
import '../datasources/business_tag_remote_data_source.dart';
import '../models/business_tag_response_model.dart';

class BusinessTagRepositoryImpl implements BusinessTagRepository {
  BusinessTagRepositoryImpl({
    required this.remoteDataSource,
  });

  final BusinessTagRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, BusinessTagResponseModel>> getAllBusinessTags(
      GetAllBusinessTagsParams params,
      ) async {
    try {
      final response = await remoteDataSource.getAllBusinessTags(
        page: params.page,
        limit: params.limit,
        status: params.status,
        search: params.search,
      );
      return Right(response);
    } catch (e) {
      return Left(
        UnknownFailure(
          message: e.toString(),
        ),
      );
    }
  }
}