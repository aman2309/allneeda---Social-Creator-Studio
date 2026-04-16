import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/favorite.dart';
import '../repositories/favorite_repository.dart';

/// Use case for creating/updating a favorite
class CreateFavorite {
  const CreateFavorite(this._repository);

  final FavoriteRepository _repository;

  Future<Either<Failure, Favorite>> call({
    required String itemId,
    required bool status,
  }) {
    return _repository.createFavorite(
      itemId: itemId,
      status: status,
    );
  }
}

