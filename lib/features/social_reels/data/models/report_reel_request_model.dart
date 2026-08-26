/// Request body for PUT /api/v2/Reel/report/:id
class ReportReelRequestModel {
  const ReportReelRequestModel({
    required this.reason,
    required this.reportType,
    required this.issueDescription,
    this.screenshot = '',
  });

  final String reason;
  final String reportType;
  final String issueDescription;
  final String screenshot;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'reason': reason,
      'reportType': reportType,
      'issueDescription': issueDescription,
      if (screenshot.isNotEmpty) 'screenshot': screenshot,
    };
  }
}
