
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';

class ChallengePreviewModel {
  final ChallengeType type;
  final String title;
  final String image;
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
    required this.title,
    this.image = "",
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