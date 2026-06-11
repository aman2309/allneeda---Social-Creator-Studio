import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../local/business_tag_master_data.dart';
import '../models/business_tag_model.dart';
import '../models/business_tag_response_model.dart';
import 'business_tag_remote_data_source.dart';

class BusinessTagRemoteDataSourceImpl implements BusinessTagRemoteDataSource {
  BusinessTagRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<BusinessTagResponseModel> getAllBusinessTags({
    int page = 1,
    int limit = 20,
    bool status = true,
  }) async {
    final apiTags = await _fetchApiTagsAllPages(status: status);
    final staticTags = status
        ? BusinessTagMasterData.allTags.where((tag) => tag.status).toList()
        : List.of(BusinessTagMasterData.allTags);
    final all = _mergeApiThenStatic(apiTags: apiTags, staticTags: staticTags);

    final safePage = page < 1 ? 1 : page;
    final safeLimit = limit < 1 ? all.length : limit;
    final start = (safePage - 1) * safeLimit;
    final end = start + safeLimit;
    final pageData = start >= all.length
        ? <BusinessTagModel>[]
        : all.sublist(start, end > all.length ? all.length : end);

    final totalPages = all.isEmpty ? 1 : (all.length / safeLimit).ceil();

    // Return models directly — a toJson/fromJson round-trip drops [isStatic].
    return BusinessTagResponseModel(
      success: true,
      message: 'Business tags fetched successfully',
      data: pageData,
      pagination: BusinessTagPaginationModel(
        currentPage: safePage,
        totalPages: totalPages,
        totalItems: all.length,
        itemsPerPage: safeLimit,
        hasNextPage: safePage < totalPages,
        hasPrevPage: safePage > 1,
      ),
    );
  }

  Future<List<BusinessTagModel>> _fetchApiTagsAllPages({
    required bool status,
  }) async {
    final collected = <BusinessTagModel>[];
    var page = 1;
    const limit = 50;
    var hasNext = true;
    while (hasNext && page <= 20) {
      try {
        final response = await _dioClient.get(
          ApiEndpoints.getAllBusinessTags,
          queryParameters: <String, dynamic>{
            'page': page,
            'limit': limit,
            'status': status,
            'Status': status,
          },
        );
        if (response.statusCode != 200) break;
        final body = response.data;
        if (body is! Map<String, dynamic>) break;

        final pageItems = _extractBusinessTagList(body);
        if (pageItems.isEmpty) break;
        collected.addAll(pageItems);

        final pagination = body['pagination'];
        if (pagination is Map<String, dynamic>) {
          final hasNextPage = pagination['hasNextPage'] == true;
          final totalPages = pagination['totalPages'];
          if (hasNextPage) {
            page += 1;
            continue;
          }
          if (totalPages is int && page < totalPages) {
            page += 1;
            continue;
          }
          hasNext = false;
        } else {
          // If pagination is absent, stop when fewer than limit items are returned.
          hasNext = pageItems.length >= limit;
          page += 1;
        }
      } on DioException {
        break;
      } catch (_) {
        break;
      }
    }
    return collected;
  }

  List<BusinessTagModel> _mergeApiThenStatic({
    required List<BusinessTagModel> apiTags,
    required List<BusinessTagModel> staticTags,
  }) {
    final merged = <BusinessTagModel>[];
    final usedIds = <int>{};

    for (final tag in apiTags) {
      if (tag.name.trim().isEmpty) continue;
      final id = tag.id > 0 ? tag.id : null;
      if (id != null) {
        if (usedIds.contains(id)) continue;
        usedIds.add(id);
      }
      merged.add(tag);
    }

    var nextGeneratedId = 100000;
    for (final tag in staticTags) {
      if (tag.name.trim().isEmpty) continue;

      var id = tag.id > 0 ? tag.id : nextGeneratedId;
      while (usedIds.contains(id)) {
        id = nextGeneratedId++;
      }
      usedIds.add(id);
      merged.add(
        BusinessTagModel(
          id: id,
          name: tag.name,
          category: tag.category,
          title: tag.title,
          description: tag.description,
          slug: tag.slug,
          image: tag.image,
          color: tag.color,
          status: tag.status,
          isStatic: tag.isStatic,
        ),
      );
    }

    return merged;
  }

  List<BusinessTagModel> _extractBusinessTagList(Map<String, dynamic> body) {
    final rawData = body['data'] ?? body['result'] ?? body['rows'];
    if (rawData is! List) return const <BusinessTagModel>[];
    final parsed = <BusinessTagModel>[];
    for (final item in rawData) {
      if (item is Map<String, dynamic>) {
        parsed.add(BusinessTagModel.fromJson(item));
      }
    }
    return parsed;
  }
}
