import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/ar_objects_response_model.dart';
import '../repositories/social_reel_repository.dart';

/// Parameters required to get AR objects by category
class GetArObjectsByCategoryParams extends Equatable {
  const GetArObjectsByCategoryParams({
    required this.categoryId,
    this.page = 1,
    this.limit = 10,
  });

  final int categoryId;
  final int page;
  final int limit;

  @override
  List<Object?> get props => [categoryId, page, limit];
}

/// Use case for getting AR objects by category
class GetArObjectsByCategory {
  const GetArObjectsByCategory(this._repository);

  final SocialReelRepository _repository;

  Future<Either<Failure, ArObjectsResponseModel>> call(
    GetArObjectsByCategoryParams params,
  ) async {
    return _repository.getArObjectsByCategory(
      params.categoryId,
      page: params.page,
      limit: params.limit,
    );
  }
}
