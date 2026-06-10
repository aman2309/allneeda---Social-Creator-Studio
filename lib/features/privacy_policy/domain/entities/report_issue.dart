/// Report Issue entity
class ReportIssueEntity {
  const ReportIssueEntity({
    required this.branchId,
    required this.typeIssue,
    required this.description,
    required this.screenShot,
    required this.status,
  });

  final int branchId;
  final String typeIssue;
  final String description;
  final String screenShot;
  final bool status;
}

/// Report Issue Response entity
class ReportIssueResponse {
  const ReportIssueResponse({
    required this.success,
    required this.message,
    this.data,
  });

  final bool success;
  final String message;
  final Map<String, dynamic>? data;
}

