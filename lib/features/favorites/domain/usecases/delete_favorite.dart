import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/favorite_repository.dart';

/// Use case for deleting a favorite
class DeleteFavorite {
  const DeleteFavorite(this._repository);

  final FavoriteRepository _repository;

  Future<Either<Failure, void>> call(String favoriteId) {
    return _repository.deleteFavorite(favoriteId);
  }
}

