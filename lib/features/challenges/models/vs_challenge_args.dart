import '../presentation/controller/challenge_controller.dart';

class VsChallengeArgs {
  final String title;
  final ChallengeType challengeType;
  final VsChallengeCategory category;

  const VsChallengeArgs({
    required this.title,
    required this.challengeType,
    required this.category,
  });
}
