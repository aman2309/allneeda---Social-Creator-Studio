import 'package:dio/dio.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/dio_client.dart';

class SearchApi {
  final DioClient _dioClient;

  SearchApi(this._dioClient);

  Future<Response> search({
    required String q,
    required String type,
    int page = 1,
    int limit = 20,
  }) {
    return _dioClient.get(
      ApiEndpoints.searchBase,
      queryParameters: {
        'q': q,
        'type': type,
        'page': page,
        'limit': limit,
      },
    );
  }

  Future<Response> suggestions({int page = 1, int limit = 20}) {
    return _dioClient.get(
      ApiEndpoints.searchSuggestions,
      queryParameters: {'page': page, 'limit': limit},
    );
  }

  Future<Response> recentSearches({int limit = 10}) {
    return _dioClient.get(
      ApiEndpoints.searchRecent,
      queryParameters: {'limit': limit},
    );
  }

  Future<Response> saveRecentSearch({
    required String keyword,
    String searchType = 'all',
  }) {
    return _dioClient.post(
      ApiEndpoints.searchRecent,
      data: {'keyword': keyword, 'searchType': searchType},
    );
  }

  Future<Response> deleteRecentSearch(int searchId) {
    return _dioClient.delete(ApiEndpoints.deleteRecentSearch(searchId));
  }

  Future<Response> clearRecentSearches() {
    return _dioClient.delete(ApiEndpoints.searchRecent);
  }
}
