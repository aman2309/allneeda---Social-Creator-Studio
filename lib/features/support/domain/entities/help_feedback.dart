import 'package:equatable/equatable.dart';

/// Help feedback entity
class HelpFeedback extends Equatable {
  const HelpFeedback({
    required this.id,
    required this.title,
    required this.description,
    this.screenshotsOrRecording,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final String? screenshotsOrRecording;
  final bool? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        screenshotsOrRecording,
        status,
        createdAt,
        updatedAt,
      ];
}
