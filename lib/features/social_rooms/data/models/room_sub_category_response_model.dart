import 'room_category_response_model.dart';
import 'room_sub_category_model.dart';

/// Response model for getAllRoomSubCategories API
class RoomSubCategoryResponseModel {
  const RoomSubCategoryResponseModel({
    required this.success,
    required this.message,
    required this.data,
    required this.pagination,
    required this.timestamp,
  });

  final bool success;
  final String message;
  final List<RoomSubCategoryModel> data;
  final PaginationModel pagination;
  final DateTime timestamp;

  factory RoomSubCategoryResponseModel.fromJson(Map<String, dynamic> json) {
    return RoomSubCategoryResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: (json['data'] as List<dynamic>?)
              ?.map(
                (e) =>
                    RoomSubCategoryModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      pagination: json['pagination'] != null
          ? PaginationModel.fromJson(json['pagination'] as Map<String, dynamic>)
          : const PaginationModel(),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.map((e) => e.toJson()).toList(),
      'pagination': pagination.toJson(),
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
