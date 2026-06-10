import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/help_feedback.dart';
import '../../domain/usecases/submit_feedback.dart';

/// Provider for feedback operations
class FeedbackProvider extends ChangeNotifier {
  FeedbackProvider(this._submitFeedback);

  final SubmitFeedback _submitFeedback;

  bool _isSubmitting = false;
  Failure? _error;
  HelpFeedback? _submittedFeedback;

  bool get isSubmitting => _isSubmitting;
  Failure? get error => _error;
  HelpFeedback? get submittedFeedback => _submittedFeedback;

  /// Submit feedback
  Future<bool> submitFeedback({
    required String title,
    required String description,
    String? screenshotsOrRecording,
    bool status = true,
  }) async {
    _isSubmitting = true;
    _error = null;
    _submittedFeedback = null;
    notifyListeners();

    final result = await _submitFeedback(
      SubmitFeedbackParams(
        title: title,
        description: description,
        screenshotsOrRecording: screenshotsOrRecording,
        status: status,
      ),
    );

    result.fold(
      (failure) {
        _error = failure;
        _isSubmitting = false;
      },
      (feedback) {
        _submittedFeedback = feedback;
        _isSubmitting = false;
      },
    );

    notifyListeners();
    return result.isRight();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Reset state
  void reset() {
    _isSubmitting = false;
    _error = null;
    _submittedFeedback = null;
    notifyListeners();
  }
}
