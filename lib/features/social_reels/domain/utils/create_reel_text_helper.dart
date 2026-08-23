import 'dart:convert';

import 'package:mr_amani_customer_app/core/error/failures.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/create_reel_request_model.dart';

/// Builds title/description for Reel create API and validates before submit.
class CreateReelTextHelper {
  CreateReelTextHelper._();

  static const int maxTitleLength = 50;
  static const int maxCaptionLength = 200;

  /// Required API field `Discription` — caption, hashtags, title, vote, emotion, or text.
  static String buildDescription({
    String title = '',
    String caption = '',
    String hashtags = '',
    String? voteQuestion,
    String? emotionTag,
    String? textPostContent,
  }) {
    final vote = voteQuestion?.trim() ?? '';
    if (vote.isNotEmpty) return vote;

    final captionParts = <String>[
      caption.trim(),
      hashtags.trim(),
    ].where((part) => part.isNotEmpty);
    if (captionParts.isNotEmpty) {
      return captionParts.join('\n');
    }

    final emotion = emotionTag?.trim() ?? '';
    if (emotion.isNotEmpty) {
      return 'Feeling ${emotion[0].toUpperCase()}${emotion.substring(1)}';
    }

    return '';
  }

  /// Optional API `title` — omit when empty (backend rejects empty strings).
  static String resolveApiTitle({
    String? explicitTitle,
    String? emotionTag,
    String? textPostContent,
    ContentType? contentType,
  }) {
    final title = explicitTitle?.trim() ?? '';
    if (title.isNotEmpty) return title;

    if (contentType == ContentType.emotions) {
      final emotion = emotionTag?.trim() ?? '';
      if (emotion.isNotEmpty) {
        return 'Feeling ${emotion[0].toUpperCase()}${emotion.substring(1)}';
      }
    }

    // Text posts: title is only what the user types in "Add a catchy title".
    // Do not fall back to textPostContent overlay text.

    return '';
  }

  /// Returns a user-facing error message, or null if valid.
  static String? validateForCreate({
    required String description,
    String? explicitTitle,
    String caption = '',
  }) {
    final title = explicitTitle?.trim() ?? '';
    if (title.length > maxTitleLength) {
      return 'Title must be $maxTitleLength characters or less';
    }

    if (caption.trim().length > maxCaptionLength) {
      return 'Caption must be $maxCaptionLength characters or less';
    }

    // Allow title-only posts. Require at least title or description.
    if (description.trim().isEmpty && title.isEmpty) {
      return 'Please add a title for your post';
    }

    return null;
  }

  static String? textFromTextPostContent(String? textPostContent) {
    if (textPostContent == null || textPostContent.trim().isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(textPostContent) as List<dynamic>;
      if (decoded.isEmpty || decoded.first is! Map) return null;
      final text = (decoded.first as Map)['text'] as String?;
      return text?.trim();
    } catch (_) {
      return null;
    }
  }

  static String messageForValidationFailure(ValidationFailure failure) {
    if (failure.hasFieldError('Discription') ||
        failure.hasFieldError('description')) {
      return 'Please add a title for your post';
    }
    if (failure.hasFieldError('title')) {
      return 'Title is optional — leave it blank or enter up to $maxTitleLength characters';
    }
    final messages = failure.getAllMessages();
    if (messages.isNotEmpty && messages != 'Validation error occurred') {
      return messages;
    }
    return 'Please check your post details and try again';
  }
}
