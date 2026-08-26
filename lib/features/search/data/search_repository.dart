import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../core/error/failures.dart';
import '../../../core/network/network_info.dart';
import '../models/paginated_response.dart';
import '../models/recent_search_item.dart';
import '../models/search_result_item.dart';
import 'search_api.dart';

class SearchRepository {
  final SearchApi _searchApi;
  final NetworkInfo _networkInfo;

  SearchRepository(this._searchApi, this._networkInfo);

  Future<Either<Failure, SearchAllResult>> searchAll(String q) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await _searchApi.search(q: q, type: 'all');
      if (response.data['success'] == true) {
        return Right(SearchAllResult.fromJson(response.data['data']));
      } else {
        return Left(
          ServerFailure(
            message: response.data['message'] ?? 'Search failed',
            statusCode: response.statusCode,
          ),
        );
      }
    } on DioException catch (e) {
      return Left(
        ServerFailure(message: e.message, statusCode: e.response?.statusCode),
      );
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, Tuple2<List<SearchResultItem>, Pagination?>>>
  searchType({
    required String q,
    required String type,
    int page = 1,
    int limit = 20,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await _searchApi.search(
        q: q,
        type: type,
        page: page,
        limit: limit,
      );
      if (response.data['success'] == true) {
        final List items = response.data['data'] as List;
        final results = items
            .map((e) => SearchResultItem.fromJson(e as Map<String, dynamic>))
            .toList();
        final pagination = response.data['pagination'] != null
            ? Pagination.fromJson(response.data['pagination'])
            : null;
        return Right(Tuple2(results, pagination));
      } else {
        return Left(
          ServerFailure(
            message: response.data['message'] ?? 'Search failed',
            statusCode: response.statusCode,
          ),
        );
      }
    } on DioException catch (e) {
      return Left(
        ServerFailure(message: e.message, statusCode: e.response?.statusCode),
      );
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, Tuple2<List<VideoResult>, Pagination?>>>
  getSuggestions({int page = 1, int limit = 20}) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await _searchApi.suggestions(page: page, limit: limit);
      if (response.data['success'] == true) {
        final List items = response.data['data'] as List;
        final results = items
            .map((e) => VideoResult.fromJson(e as Map<String, dynamic>))
            .toList();
        final pagination = response.data['pagination'] != null
            ? Pagination.fromJson(response.data['pagination'])
            : null;
        return Right(Tuple2(results, pagination));
      } else {
        return Left(
          ServerFailure(
            message: response.data['message'] ?? 'Failed to get suggestions',
            statusCode: response.statusCode,
          ),
        );
      }
    } on DioException catch (e) {
      return Left(
        ServerFailure(message: e.message, statusCode: e.response?.statusCode),
      );
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, List<RecentSearchItem>>> getRecentSearches({
    int limit = 10,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await _searchApi.recentSearches(limit: limit);
      if (response.data['success'] == true) {
        final List items = response.data['data'] as List;
        final results = items
            .map((e) => RecentSearchItem.fromJson(e as Map<String, dynamic>))
            .toList();
        return Right(results);
      } else {
        return Left(
          ServerFailure(
            message:
                response.data['message'] ?? 'Failed to get recent searches',
            statusCode: response.statusCode,
          ),
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return const Left(
          AuthFailure(message: 'Login required for search history'),
        );
      }
      return Left(
        ServerFailure(message: e.message, statusCode: e.response?.statusCode),
      );
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, RecentSearchItem>> saveRecentSearch({
    required String keyword,
    String searchType = 'all',
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await _searchApi.saveRecentSearch(
        keyword: keyword,
        searchType: searchType,
      );
      if (response.data['success'] == true) {
        return Right(RecentSearchItem.fromJson(response.data['data']));
      } else {
        return Left(
          ServerFailure(
            message: response.data['message'] ?? 'Failed to save recent search',
            statusCode: response.statusCode,
          ),
        );
      }
    } on DioException catch (e) {
      return Left(
        ServerFailure(message: e.message, statusCode: e.response?.statusCode),
      );
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, Unit>> deleteRecentSearch(int searchId) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await _searchApi.deleteRecentSearch(searchId);
      if (response.data['success'] == true) {
        return const Right(unit);
      } else {
        return Left(
          ServerFailure(
            message:
                response.data['message'] ?? 'Failed to delete recent search',
            statusCode: response.statusCode,
          ),
        );
      }
    } on DioException catch (e) {
      return Left(
        ServerFailure(message: e.message, statusCode: e.response?.statusCode),
      );
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, Unit>> clearRecentSearches() async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await _searchApi.clearRecentSearches();
      if (response.data['success'] == true) {
        return const Right(unit);
      } else {
        return Left(
          ServerFailure(
            message:
                response.data['message'] ?? 'Failed to clear recent searches',
            statusCode: response.statusCode,
          ),
        );
      }
    } on DioException catch (e) {
      return Left(
        ServerFailure(message: e.message, statusCode: e.response?.statusCode),
      );
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
