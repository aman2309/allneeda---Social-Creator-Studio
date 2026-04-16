import '../entities/room.dart';

/// Create room response entity
class CreateRoomResponse {
  const CreateRoomResponse({
    required this.success,
    this.message,
    this.data,
  });

  final bool success;
  final String? message;
  final Room? data;
}

