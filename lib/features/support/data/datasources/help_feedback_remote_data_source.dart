import '../models/help_feedback_model.dart';

/// Remote data source for help feedback operations
abstract class HelpFeedbackRemoteDataSource {
  /// Submit help feedback
  Future<HelpFeedbackModel> submitFeedback({
    required String title,
    required String description,
    String? screenshotsOrRecording,
    bool status = true,
  });
}
