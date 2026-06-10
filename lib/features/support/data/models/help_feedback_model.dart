import '../../domain/entities/help_feedback.dart';

/// Help feedback model for JSON serialization
class HelpFeedbackModel extends HelpFeedback {
  const HelpFeedbackModel({
    required super.id,
    required super.title,
    required super.description,
    super.screenshotsOrRecording,
    super.status,
    super.createdAt,
    super.updatedAt,
  });

  /// Create model from JSON
  factory HelpFeedbackModel.fromJson(Map<String, dynamic> json) {
    return HelpFeedbackModel(
      id: json['_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['Description']?.toString() ?? '',
      screenshotsOrRecording: json['ScreenshotsorRecording']?.toString(),
      status: json['Status'] as bool?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  /// Convert model to JSON
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'Description': description,
      if (screenshotsOrRecording != null)
        'ScreenshotsorRecording': screenshotsOrRecording,
      'Status': status ?? true,
    };
  }

  /// Convert entity to model
  factory HelpFeedbackModel.fromEntity(HelpFeedback entity) {
    return HelpFeedbackModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      screenshotsOrRecording: entity.screenshotsOrRecording,
      status: entity.status,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
