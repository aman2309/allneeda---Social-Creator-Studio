import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/ar_categories_response_model.dart';
import '../repositories/social_reel_repository.dart';

/// Parameters required to get AR categories
class GetArCategoriesParams extends Equatable {
  const GetArCategoriesParams({this.page = 1, this.limit = 10});

  final int page;
  final int limit;

  @override
  List<Object?> get props => [page, limit];
}

/// Use case for getting AR categories
class GetArCategories {
  const GetArCategories(this._repository);

  final SocialReelRepository _repository;

  Future<Either<Failure, ArCategoriesResponseModel>> call(
    GetArCategoriesParams params,
  ) {
    return _repository.getArCategories(page: params.page, limit: params.limit);
  }
}
