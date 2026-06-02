import '../models/report_issue_model.dart';

/// Remote data source interface for Report Issue
abstract class ReportIssueRemoteDataSource {
  Future<ReportIssueResponseModel> reportIssue(ReportIssueModel reportIssue);
}

