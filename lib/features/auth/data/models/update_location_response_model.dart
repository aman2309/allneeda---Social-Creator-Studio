import '../../domain/entities/update_location_response.dart';

/// Update location response model
class UpdateLocationResponseModel extends UpdateLocationResponse {
  const UpdateLocationResponseModel({
    super.success,
    super.message,
    super.data,
  });

  factory UpdateLocationResponseModel.fromJson(Map<String, dynamic> json) {
    return UpdateLocationResponseModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data,
    };
  }
}

