import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/report_issue.dart';
import '../../domain/repositories/report_issue_repository.dart';
import '../datasources/report_issue_remote_data_source.dart';
import '../models/report_issue_model.dart';

/// Report Issue repository implementation
class ReportIssueRepositoryImpl implements ReportIssueRepository {
  ReportIssueRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final ReportIssueRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, ReportIssueResponse>> reportIssue(
    ReportIssueEntity reportIssue,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final model = ReportIssueModel(
          branchId: reportIssue.branchId,
          typeIssue: reportIssue.typeIssue,
          description: reportIssue.description,
          screenShot: reportIssue.screenShot,
          status: reportIssue.status,
        );
        final response = await remoteDataSource.reportIssue(model);
        return Right(response);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(
          ServerFailure(message: e.message, statusCode: e.statusCode),
        );
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }
}
