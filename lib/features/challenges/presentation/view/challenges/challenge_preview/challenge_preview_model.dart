import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';

class ChallengePreviewModel {
  final ChallengeType type;

  /// Common
  final String title;
  final String image;

  /// VS Challenge
  final String image1;
  final String image2;

  final String title1;
  final String title2;

  final String question;
  final List<String> options;

  final String caption;
  final String hashtag;

  final String location;
  final String mention;
  final String link;

  final int duration;

  final String musicName;

  const ChallengePreviewModel({
    required this.type,

    this.title = "",
    this.image = "",

    /// VS
    this.image1 = "",
    this.image2 = "",

    this.title1 = "",
    this.title2 = "",

    this.question = "",
    this.options = const [],

    this.caption = "",
    this.hashtag = "",

    this.location = "",
    this.mention = "",
    this.link = "",

    this.duration = 0,

    this.musicName = "",
  });

  ChallengePreviewModel copyWith({
    ChallengeType? type,

    String? title,
    String? image,

    String? image1,
    String? image2,

    String? title1,
    String? title2,

    String? question,
    List<String>? options,

    String? caption,
    String? hashtag,

    String? location,
    String? mention,
    String? link,

    int? duration,

    String? musicName,
  }) {
    return ChallengePreviewModel(
      type: type ?? this.type,

      title: title ?? this.title,
      image: image ?? this.image,

      image1: image1 ?? this.image1,
      image2: image2 ?? this.image2,

      title1: title1 ?? this.title1,
      title2: title2 ?? this.title2,

      question: question ?? this.question,
      options: options ?? this.options,

      caption: caption ?? this.caption,
      hashtag: hashtag ?? this.hashtag,

      location: location ?? this.location,
      mention: mention ?? this.mention,
      link: link ?? this.link,

      duration: duration ?? this.duration,

      musicName: musicName ?? this.musicName,
    );
  }
}
