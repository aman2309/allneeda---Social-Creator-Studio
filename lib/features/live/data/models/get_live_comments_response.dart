import 'send_live_comment_response.dart';

class GetLiveCommentsResponse {
  final bool success;
  final String message;
  final List<LiveCommentData> data;
  final LiveCommentsPagination? pagination;

  GetLiveCommentsResponse({
    required this.success,
    required this.message,
    required this.data,
    this.pagination,
  });

  factory GetLiveCommentsResponse.fromJson(Map<String, dynamic> json) {
    return GetLiveCommentsResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data:
          (json['data'] as List<dynamic>?)
              ?.map((e) => LiveCommentData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      pagination: json['pagination'] != null
          ? LiveCommentsPagination.fromJson(json['pagination'])
          : null,
    );
  }
}

class LiveCommentsPagination {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final bool hasNextPage;
  final bool hasPrevPage;

  LiveCommentsPagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  factory LiveCommentsPagination.fromJson(Map<String, dynamic> json) {
    return LiveCommentsPagination(
      currentPage: json['currentPage'] ?? 1,
      totalPages: json['totalPages'] ?? 1,
      totalItems: json['totalItems'] ?? 0,
      itemsPerPage: json['itemsPerPage'] ?? 10,
      hasNextPage: json['hasNextPage'] ?? false,
      hasPrevPage: json['hasPrevPage'] ?? false,
    );
  }
}
