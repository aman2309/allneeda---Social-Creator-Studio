import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/ar_objects_response_model.dart';
import '../repositories/social_reel_repository.dart';

/// Parameters required to get all AR objects
class GetAllArObjectsParams extends Equatable {
  const GetAllArObjectsParams({
    this.page = 1,
    this.limit = 10,
  });

  final int page;
  final int limit;

  @override
  List<Object?> get props => [page, limit];
}

/// Use case for getting all AR objects without category filter
class GetAllArObjects {
  const GetAllArObjects(this._repository);

  final SocialReelRepository _repository;

  Future<Either<Failure, ArObjectsResponseModel>> call(
    GetAllArObjectsParams params,
  ) async {
    return _repository.getAllArObjects(
      page: params.page,
      limit: params.limit,
    );
  }
}

