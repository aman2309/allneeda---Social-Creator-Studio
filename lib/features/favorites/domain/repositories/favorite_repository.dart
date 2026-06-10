import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/favorite.dart';

/// Repository contract for favorites
abstract class FavoriteRepository {
  Future<Either<Failure, Favorite>> createFavorite({
    required String itemId,
    required bool status,
  });

  Future<Either<Failure, List<Favorite>>> getFavoritesByAuth({
    int page = 1,
    int limit = 10,
  });

  Future<Either<Failure, void>> deleteFavorite(String favoriteId);
}

