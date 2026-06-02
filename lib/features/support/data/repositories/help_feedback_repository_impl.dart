import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/help_feedback.dart';
import '../../domain/repositories/help_feedback_repository.dart';
import '../datasources/help_feedback_remote_data_source.dart';

/// Help feedback repository implementation
class HelpFeedbackRepositoryImpl implements HelpFeedbackRepository {
  HelpFeedbackRepositoryImpl(this._remoteDataSource);

  final HelpFeedbackRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, HelpFeedback>> submitFeedback({
    required String title,
    required String description,
    String? screenshotsOrRecording,
    bool status = true,
  }) async {
    try {
      final feedback = await _remoteDataSource.submitFeedback(
        title: title,
        description: description,
        screenshotsOrRecording: screenshotsOrRecording,
        status: status,
      );
      return Right(feedback);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: ${e.toString()}'));
    }
  }
}
