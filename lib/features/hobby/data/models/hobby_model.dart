/// Hobby model from API
class HobbyModel {
  const HobbyModel({
    required this.id,
    required this.name,
    required this.status,
    this.hobbyId,
  });

  final String id;
  final String name;
  final bool status;
  final int? hobbyId;

  factory HobbyModel.fromJson(Map<String, dynamic> json) {
    return HobbyModel(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      status: json['Status'] as bool? ?? true,
      hobbyId: json['Hobby_id'] as int?,
    );
  }
}
