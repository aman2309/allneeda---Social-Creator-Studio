import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/favorite.dart';
import '../repositories/favorite_repository.dart';

/// Use case for getting favorites by authenticated user
class GetFavoritesByAuth {
  const GetFavoritesByAuth(this._repository);

  final FavoriteRepository _repository;

  Future<Either<Failure, List<Favorite>>> call({
    int page = 1,
    int limit = 10,
  }) {
    return _repository.getFavoritesByAuth(
      page: page,
      limit: limit,
    );
  }
}

