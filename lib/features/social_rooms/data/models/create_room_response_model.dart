import '../../domain/entities/create_room_response.dart';
import 'room_model.dart';

/// Create room response model
class CreateRoomResponseModel extends CreateRoomResponse {
  const CreateRoomResponseModel({
    required super.success,
    super.message,
    super.data,
  });

  factory CreateRoomResponseModel.fromJson(Map<String, dynamic> json) {
    return CreateRoomResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      data: json['data'] != null
          ? RoomModel.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      if (message != null) 'message': message,
      if (data != null)
        'data': (data as RoomModel).toJson(),
    };
  }
}

