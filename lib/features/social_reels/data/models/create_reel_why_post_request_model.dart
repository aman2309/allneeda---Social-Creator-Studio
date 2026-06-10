/// Request model for creating a reel why post
class CreateReelWhyPostRequestModel {
  const CreateReelWhyPostRequestModel({
    required this.realPostId,
    required this.reportBy,
    required this.description,
  });

  final int realPostId;
  final int reportBy;
  final String description;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'Real_Post_id': realPostId,
      'ReportBy': reportBy,
      'Description': description,
    };
  }
}
