import 'package:equatable/equatable.dart';
import 'ar_category_model.dart';

class ArCategoriesResponseModel extends Equatable {
  const ArCategoriesResponseModel({
    required this.success,
    required this.message,
    required this.data,
    required this.pagination,
    required this.timestamp,
  });

  factory ArCategoriesResponseModel.fromJson(Map<String, dynamic> json) {
    return ArCategoriesResponseModel(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: (json['data'] as List<dynamic>)
          .map((item) => ArCategoryModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      pagination: ArCategoriesPagination.fromJson(
        json['pagination'] as Map<String, dynamic>,
      ),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  final bool success;
  final String message;
  final List<ArCategoryModel> data;
  final ArCategoriesPagination pagination;
  final DateTime timestamp;

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.map((item) => item.toJson()).toList(),
      'pagination': pagination.toJson(),
      'timestamp': timestamp.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [success, message, data, pagination, timestamp];
}

class ArCategoriesPagination extends Equatable {
  const ArCategoriesPagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  factory ArCategoriesPagination.fromJson(Map<String, dynamic> json) {
    return ArCategoriesPagination(
      currentPage: json['currentPage'] as int,
      totalPages: json['totalPages'] as int,
      totalItems: json['totalItems'] as int,
      itemsPerPage: json['itemsPerPage'] as int,
      hasNextPage: json['hasNextPage'] as bool,
      hasPrevPage: json['hasPrevPage'] as bool,
    );
  }

  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final bool hasNextPage;
  final bool hasPrevPage;

  Map<String, dynamic> toJson() {
    return {
      'currentPage': currentPage,
      'totalPages': totalPages,
      'totalItems': totalItems,
      'itemsPerPage': itemsPerPage,
      'hasNextPage': hasNextPage,
      'hasPrevPage': hasPrevPage,
    };
  }

  @override
  List<Object?> get props => [
    currentPage,
    totalPages,
    totalItems,
    itemsPerPage,
    hasNextPage,
    hasPrevPage,
  ];
}
