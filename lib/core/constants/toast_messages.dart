/// Professional, user-friendly toast/snackbar messages.
/// Use these constants instead of hardcoded strings for consistency.
class ToastMessages {
  ToastMessages._();

  // Success
  static const String profileUpdated = 'Profile updated successfully';
  static const String mediaSaved = 'Media saved to your device';
  static const String postPublished = 'Post published successfully';
  static const String storyCreated = 'Story shared successfully';
  static const String draftSaved = 'Draft saved successfully';
  static const String draftUpdated = 'Draft updated successfully';
  static const String postDeleted = 'Post deleted successfully';
  static const String draftDeleted = 'Draft deleted successfully';
  static const String postUpdated = 'Post updated successfully';
  static const String postSaved = 'Post saved successfully';
  static const String postUnsaved = 'Post removed from saved';
  static const String settingsSaved = 'Settings saved successfully';
  static const String reportSubmitted = 'Report submitted successfully';
  static const String feedbackSubmitted = 'Feedback submitted successfully';

  // Errors - user-friendly, avoid technical jargon
  static const String genericError =
      'Something went wrong. Please try again.';
  static const String networkError =
      'Connection issue. Please check your network and try again.';
  static const String imageSelectError =
      'Unable to select image. Please try again.';
  static const String uploadError =
      'Unable to upload. Please try again.';
  static const String downloadError =
      'Unable to download. Please try again.';
  static const String storagePermissionError =
      'Storage permission is required. Please enable it in app settings.';
  static const String downloadDirectoryError =
      'Unable to access download folder. Please check app permissions.';
  static const String micPermissionError =
      'Microphone permission is required for this feature.';
  static const String cameraPermissionError =
      'Camera permission is required for this feature.';
}
