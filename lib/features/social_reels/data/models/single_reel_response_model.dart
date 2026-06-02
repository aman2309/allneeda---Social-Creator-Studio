import 'reel_model.dart';

/// Response model for getReelById API (returns single reel)
class SingleReelResponseModel {
  const SingleReelResponseModel({
    required this.success,
    required this.message,
    required this.data,
    required this.timestamp,
  });

  final bool success;
  final String message;
  final ReelModel data;
  final DateTime timestamp;

  factory SingleReelResponseModel.fromJson(Map<String, dynamic> json) {
    return SingleReelResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: json['data'] != null
          ? ReelModel.fromJson(json['data'] as Map<String, dynamic>)
          : throw const FormatException('Missing data field in response'),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.toJson(),
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
