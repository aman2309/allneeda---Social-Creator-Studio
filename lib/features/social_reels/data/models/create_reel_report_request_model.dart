/// Request body for POST /social/api/v2/reelReports/create
class CreateReelReportRequestModel {
  const CreateReelReportRequestModel({
    required this.realPostId,
    required this.typeOfIssue,
    this.description = '',
  });

  final int realPostId;
  final String typeOfIssue;
  final String description;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'Real_Post_id': realPostId,
      'typeOfIssue': typeOfIssue,
      'Description': description,
    };
  }
}
