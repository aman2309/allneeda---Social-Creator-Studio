import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/favorite.dart';
import '../../domain/usecases/create_favorite.dart';
import '../../domain/usecases/delete_favorite.dart';
import '../../domain/usecases/get_favorites_by_auth.dart';

/// Provider for favorites management
class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(
    this._getFavoritesByAuth,
    this._createFavorite,
    this._deleteFavorite,
  );

  final GetFavoritesByAuth _getFavoritesByAuth;
  final CreateFavorite _createFavorite;
  final DeleteFavorite _deleteFavorite;

  bool _isLoading = false;
  bool _isCreating = false;
  bool _isDeleting = false;
  Failure? _error;
  Failure? _createError;
  Failure? _deleteError;
  List<Favorite> _favorites = [];
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasNextPage = false;

  bool get isLoading => _isLoading;
  bool get isCreating => _isCreating;
  bool get isDeleting => _isDeleting;
  Failure? get error => _error;
  Failure? get createError => _createError;
  Failure? get deleteError => _deleteError;
  List<Favorite> get favorites => _favorites;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get hasNextPage => _hasNextPage;

  /// Load favorites by authenticated user
  Future<void> loadFavorites({int page = 1, int limit = 10}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getFavoritesByAuth(page: page, limit: limit);

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (favorites) {
        if (page == 1) {
          _favorites = favorites;
        } else {
          _favorites.addAll(favorites);
        }
        _currentPage = page;
        _isLoading = false;
      },
    );

    notifyListeners();
  }

  /// Create or update a favorite
  Future<void> createFavorite({
    required String itemId,
    required bool status,
  }) async {
    _isCreating = true;
    _createError = null;
    notifyListeners();

    final result = await _createFavorite(
      itemId: itemId,
      status: status,
    );

    result.fold(
      (failure) {
        _createError = failure;
        _isCreating = false;
      },
      (favorite) {
        // If status is true, add to list; if false, remove from list
        if (status) {
          // Check if already exists
          final index = _favorites.indexWhere((f) => f.id == favorite.id);
          if (index >= 0) {
            _favorites[index] = favorite;
          } else {
            _favorites.insert(0, favorite);
          }
        } else {
          _favorites.removeWhere((f) => f.id == favorite.id);
        }
        _isCreating = false;
      },
    );

    notifyListeners();
  }

  /// Refresh favorites
  Future<void> refresh() async {
    await loadFavorites(page: 1);
  }

  /// Load more favorites (pagination)
  Future<void> loadMore({int limit = 10}) async {
    if (!_isLoading && _hasNextPage) {
      await loadFavorites(page: _currentPage + 1, limit: limit);
    }
  }

  /// Delete a favorite
  Future<void> deleteFavorite(String favoriteId) async {
    _isDeleting = true;
    _deleteError = null;
    notifyListeners();

    final result = await _deleteFavorite(favoriteId);

    result.fold(
      (failure) {
        _deleteError = failure;
        _isDeleting = false;
      },
      (_) {
        // Remove from local list
        _favorites.removeWhere((f) => f.id == favoriteId);
        _isDeleting = false;
      },
    );

    notifyListeners();
  }
}

