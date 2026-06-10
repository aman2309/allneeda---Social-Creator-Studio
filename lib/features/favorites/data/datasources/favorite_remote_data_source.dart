import '../models/favorite_model.dart';

/// Remote data source contract for favorites
abstract class FavoriteRemoteDataSource {
  Future<FavoriteModel> createFavorite({
    required String itemId,
    required bool status,
  });

  Future<List<FavoriteModel>> getFavoritesByAuth({
    int page = 1,
    int limit = 10,
  });

  Future<void> deleteFavorite(String favoriteId);
}

