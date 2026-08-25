/// Response data for reel report APIs — used by both
/// POST /social/api/v2/reelReports/create and
/// GET  /social/api/v2/reelReports/getById/{Reel_Reports_id}
class CreateReelReportDataModel {
  const CreateReelReportDataModel({
    this.mongoId,
    this.realPostId,
    this.reportBy,
    this.reportedUserId,
    this.description,
    this.typeOfIssue,
    this.status,
    this.reviewStatus,
    this.reviewedBy,
    this.reviewedAt,
    this.adminNote,
    this.createdBy,
    this.updatedBy,
    this.statusLabel,
    this.reelReportsId,
    this.createdAt,
    this.updatedAt,
    this.reportedUserName,
    this.reportedUserImage,
    this.reportedUserMongoId,
  });

  /// Mongo `_id` of the report document (getById responses).
  final String? mongoId;
  final int? realPostId;
  final int? reportBy;
  final int? reportedUserId;
  final String? description;
  final String? typeOfIssue;

  /// Raw `Status` boolean from the API (nullable-safe).
  final bool? status;

  /// e.g. "pending"
  final String? reviewStatus;
  final int? reviewedBy;
  final DateTime? reviewedAt;
  final String? adminNote;
  final int? createdBy;
  final int? updatedBy;

  /// e.g. "Under review"
  final String? statusLabel;
  final int? reelReportsId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Reported user's display name / image (from nested `reportedUser` object).
  final String? reportedUserName;
  final String? reportedUserImage;

  /// Mongo `_id` of the reported user.
  final String? reportedUserMongoId;

  factory CreateReelReportDataModel.fromJson(Map<String, dynamic> json) {
    int? parseInt(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      return int.tryParse(value.toString());
    }

    final reportedUser = json['reportedUser'] is Map<String, dynamic>
        ? json['reportedUser'] as Map<String, dynamic>
        : null;

    String? parseString(dynamic value) {
      if (value == null) return null;
      final parsed = value.toString().trim();
      return parsed.isEmpty ? null : parsed;
    }

    DateTime? parseDate(dynamic value) =>
        DateTime.tryParse(parseString(value) ?? '');

    return CreateReelReportDataModel(
      mongoId: parseString(json['_id']),
      realPostId: parseInt(json['Real_Post_id'] ?? json['realPostId']),
      reportBy: parseInt(json['ReportBy'] ?? json['reportBy']),
      reportedUserId: parseInt(json['ReportedUser'] ?? json['reportedUser_id']),
      description: parseString(json['Description'] ?? json['description']),
      typeOfIssue: parseString(json['typeOfIssue']),
      status: json['Status'] is bool ? json['Status'] as bool : null,
      reviewStatus: parseString(json['reviewStatus']),
      reviewedBy: parseInt(json['reviewedBy']),
      reviewedAt: parseDate(json['reviewed_at']),
      adminNote: parseString(json['adminNote']),
      createdBy: parseInt(json['created_by']),
      updatedBy: parseInt(json['updated_by']),
      statusLabel: parseString(json['statusLabel']),
      reelReportsId: parseInt(json['Reel_Reports_id'] ?? json['reelReportsId']),
      createdAt: parseDate(json['created_at'] ?? json['createdAt']),
      updatedAt: parseDate(json['updated_at']),
      reportedUserName: parseString(reportedUser?['fullName']),
      reportedUserImage: parseString(reportedUser?['user_image']),
      reportedUserMongoId: parseString(reportedUser?['_id'] ?? reportedUser?['id']),
    );
  }
}

/// Full response wrapper for the create reel report API.
class CreateReelReportResponseModel {
  const CreateReelReportResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  final bool success;
  final String message;
  final CreateReelReportDataModel? data;

  factory CreateReelReportResponseModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return CreateReelReportResponseModel(
      success: json['success'] is bool
          ? json['success'] as bool
          : false,
      message: json['message']?.toString() ?? '',
      data: rawData is Map<String, dynamic>
          ? CreateReelReportDataModel.fromJson(rawData)
          : null,
    );
  }
}
