/// Enum for post modes in social creation
enum SocialPostMode { normal, vote, ar, emotions }

/// Emotion label for detection and manual override (happy / sad / neutral / mixed)
enum EmotionLabel {
  happy('happy'),
  sad('sad'),
  neutral('neutral'),
  mixed('mixed');

  const EmotionLabel(this.value);
  final String value;

  String get displayName {
    switch (this) {
      case EmotionLabel.happy:
        return 'Happy';
      case EmotionLabel.sad:
        return 'Sad';
      case EmotionLabel.neutral:
        return 'Neutral';
      case EmotionLabel.mixed:
        return 'Mixed';
    }
  }

  /// Emoji for this emotion (stored with post/reel).
  String get emoji {
    switch (this) {
      case EmotionLabel.happy:
        return '😊';
      case EmotionLabel.sad:
        return '😢';
      case EmotionLabel.neutral:
        return '😐';
      case EmotionLabel.mixed:
        return '😌';
    }
  }
}

/// Map emotion tag string (e.g. from API) to emoji. Use for posting and display.
const Map<String, String> emotionTagToEmoji = {
  'happy': '😊',
  'sad': '😢',
  'neutral': '😐',
  'mixed': '😌',
};

/// Visibility for emotion posts (Public / Followers only / Close friends / Private)
enum EmotionVisibility {
  public('public'),
  followers('followers'),
  closeFriends('close_friends'),
  private_('private');

  const EmotionVisibility(this.value);
  final String value;

  String get displayName {
    switch (this) {
      case EmotionVisibility.public:
        return 'Public';
      case EmotionVisibility.followers:
        return 'Followers only';
      case EmotionVisibility.closeFriends:
        return 'Close friends';
      case EmotionVisibility.private_:
        return 'Private (Journal)';
    }
  }
}

/// Data passed from Emotions page → Result page → Create post
class EmotionData {
  const EmotionData({
    required this.emotion,
    this.confidence = 0.0,
    this.source = 'text',
    this.text,
  });

  final EmotionLabel emotion;
  final double confidence;

  /// Source: 'text' | 'face' | 'voice'
  final String source;
  final String? text;

  EmotionData copyWith({
    EmotionLabel? emotion,
    double? confidence,
    String? source,
    String? text,
  }) {
    return EmotionData(
      emotion: emotion ?? this.emotion,
      confidence: confidence ?? this.confidence,
      source: source ?? this.source,
      text: text ?? this.text,
    );
  }
}

/// State for a vote post
class VoteState {
  const VoteState({
    this.question = '',
    this.options = const ['Yes', 'No', 'others'],
    this.enabled = false,
    this.expiry,
  });

  final String question;
  final List<String> options;
  final bool enabled;
  final DateTime? expiry;

  VoteState copyWith({
    String? question,
    List<String>? options,
    bool? enabled,
    DateTime? expiry,
  }) {
    return VoteState(
      question: question ?? this.question,
      options: options ?? this.options,
      enabled: enabled ?? this.enabled,
      expiry: expiry ?? this.expiry,
    );
  }
}
