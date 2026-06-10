import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/report_issue.dart';

/// Repository interface for Report Issue
abstract class ReportIssueRepository {
  Future<Either<Failure, ReportIssueResponse>> reportIssue(
    ReportIssueEntity reportIssue,
  );
}

