import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/report_issue.dart';
import '../repositories/report_issue_repository.dart';

/// Use case for reporting an issue
class ReportIssue {
  const ReportIssue(this.repository);

  final ReportIssueRepository repository;

  Future<Either<Failure, ReportIssueResponse>> call(
    ReportIssueEntity reportIssue,
  ) async {
    return await repository.reportIssue(reportIssue);
  }
}

