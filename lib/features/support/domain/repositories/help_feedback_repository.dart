import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/help_feedback.dart';

/// Repository interface for help feedback operations
abstract class HelpFeedbackRepository {
  /// Submit help feedback
  Future<Either<Failure, HelpFeedback>> submitFeedback({
    required String title,
    required String description,
    String? screenshotsOrRecording,
    bool status = true,
  });
}
