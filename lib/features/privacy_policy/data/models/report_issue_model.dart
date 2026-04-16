import '../../domain/entities/report_issue.dart';

/// Report Issue data model
class ReportIssueModel extends ReportIssueEntity {
  const ReportIssueModel({
    required super.branchId,
    required super.typeIssue,
    required super.description,
    required super.screenShot,
    required super.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'Branch_id': branchId,
      'TypeIssue': typeIssue,
      'Description': description,
      'ScreenShot': screenShot,
      'Status': status,
    };
  }
}

/// Report Issue Response data model
class ReportIssueResponseModel extends ReportIssueResponse {
  const ReportIssueResponseModel({
    required super.success,
    required super.message,
    super.data,
  });

  factory ReportIssueResponseModel.fromJson(Map<String, dynamic> json) {
    return ReportIssueResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: json['data'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      if (data != null) 'data': data,
    };
  }
}

