import 'reel_response_model.dart' show PaginationModel;

/// Response for GET /api/v2/Reel_Reports/getByAuth
class ReelReportsResponseModel {
  const ReelReportsResponseModel({
    required this.success,
    required this.message,
    required this.data,
    required this.pagination,
    required this.timestamp,
  });

  final bool success;
  final String message;
  final List<Map<String, dynamic>> data;
  final PaginationModel pagination;
  final DateTime timestamp;

  factory ReelReportsResponseModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return ReelReportsResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: rawData is List
          ? rawData
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList()
          : [],
      pagination: json['pagination'] is Map<String, dynamic>
          ? PaginationModel.fromJson(
              json['pagination'] as Map<String, dynamic>,
            )
          : const PaginationModel(),
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
