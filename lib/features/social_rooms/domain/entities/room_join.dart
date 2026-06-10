/// Room join entity
class RoomJoin {
  const RoomJoin({
    this.id,
    required this.roomId,
    required this.joinBy,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  final String? id;
  final int roomId;
  final int joinBy;
  final bool status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}
