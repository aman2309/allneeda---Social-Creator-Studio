import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/help_feedback.dart';
import '../repositories/help_feedback_repository.dart';

/// Parameters for submitting feedback
class SubmitFeedbackParams {
  const SubmitFeedbackParams({
    required this.title,
    required this.description,
    this.screenshotsOrRecording,
    this.status = true,
  });

  final String title;
  final String description;
  final String? screenshotsOrRecording;
  final bool status;
}

/// Use case to submit help feedback
class SubmitFeedback {
  SubmitFeedback(this._repository);

  final HelpFeedbackRepository _repository;

  Future<Either<Failure, HelpFeedback>> call(
    SubmitFeedbackParams params,
  ) async {
    return await _repository.submitFeedback(
      title: params.title,
      description: params.description,
      screenshotsOrRecording: params.screenshotsOrRecording,
      status: params.status,
    );
  }
}
