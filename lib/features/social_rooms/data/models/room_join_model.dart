import '../../domain/entities/room_join.dart';

/// Room join data model
class RoomJoinModel extends RoomJoin {
  const RoomJoinModel({
    super.id,
    required super.roomId,
    required super.joinBy,
    required super.status,
    super.createdAt,
    super.updatedAt,
  });

  factory RoomJoinModel.fromJson(Map<String, dynamic> json) {
    return RoomJoinModel(
      id: json['_id'] as String?,
      roomId: json['Room_id'] as int? ?? json['room_id'] as int,
      joinBy: json['join_by'] as int,
      status: json['Status'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'Room_id': roomId,
      'join_by': joinBy,
      'Status': status,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  /// Create a request JSON for creating a room join
  Map<String, dynamic> toCreateRequest() {
    return {
      'Room_id': roomId,
      'join_by': joinBy,
      'Status': status,
    };
  }
}
