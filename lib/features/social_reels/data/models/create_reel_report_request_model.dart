/// Request model for creating a reel report
class CreateReelReportRequestModel {
  const CreateReelReportRequestModel({
    required this.realPostId,
    required this.reportBy,
    required this.description,
    this.image = '',
    this.typeOfIssue = '',
  });

  final int realPostId;
  final int reportBy;
  final String description;
  final String image;
  final String typeOfIssue;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'Real_Post_id': realPostId,
      'ReportBy': reportBy,
      'Description': description,
      'image': image,
      'typeOfIssue': typeOfIssue,
    };
  }
}
