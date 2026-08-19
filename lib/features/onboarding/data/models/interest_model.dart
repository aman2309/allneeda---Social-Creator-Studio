/// Model for a selectable interest from the interest-selection step
class InterestModel {
  const InterestModel({required this.interestId, required this.name});

  final int interestId;
  final String name;

  factory InterestModel.fromJson(Map<String, dynamic> json) {
    return InterestModel(
      interestId: json['interest_id'] as int? ?? 0,
      name: json['name']?.toString() ?? '',
    );
  }
}
