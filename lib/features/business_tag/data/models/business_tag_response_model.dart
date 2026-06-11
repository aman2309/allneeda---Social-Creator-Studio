import 'business_tag_model.dart';

class BusinessTagResponseModel {
  const BusinessTagResponseModel({
    required this.success,
    required this.message,
    required this.data,
    required this.pagination,
  });

  final bool success;
  final String message;
  final List<BusinessTagModel> data;
  final BusinessTagPaginationModel pagination;

  factory BusinessTagResponseModel.fromJson(Map<String, dynamic> json) {
    return BusinessTagResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: (json['data'] as List<dynamic>?)
              ?.map(
                (e) => BusinessTagModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      pagination: json['pagination'] != null
          ? BusinessTagPaginationModel.fromJson(
              json['pagination'] as Map<String, dynamic>,
            )
          : const BusinessTagPaginationModel(),
    );
  }
}

class BusinessTagPaginationModel {
  const BusinessTagPaginationModel({
    this.currentPage = 1,
    this.totalPages = 1,
    this.totalItems = 0,
    this.itemsPerPage = 20,
    this.hasNextPage = false,
    this.hasPrevPage = false,
  });

  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final bool hasNextPage;
  final bool hasPrevPage;

  factory BusinessTagPaginationModel.fromJson(Map<String, dynamic> json) {
    return BusinessTagPaginationModel(
      currentPage: json['currentPage'] as int? ?? 1,
      totalPages: json['totalPages'] as int? ?? 1,
      totalItems: json['totalItems'] as int? ?? 0,
      itemsPerPage: json['itemsPerPage'] as int? ?? 20,
      hasNextPage: json['hasNextPage'] as bool? ?? false,
      hasPrevPage: json['hasPrevPage'] as bool? ?? false,
    );
  }
}
