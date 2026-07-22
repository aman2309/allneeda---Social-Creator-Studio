import '../../../core/constants/app_constants.dart';

class ChallengeApiConstants {
  static String get baseUrl => AppConstants.socialApiBaseUrl;

  static String get uploadBaseUrl => '${AppConstants.apiV2BaseUrl}/';

  static const String createChallenge = "/v2/challenge/create";

  static const createGroup = "/v2/challengeGroup/create";

  static const String uploadImage = "/v2/upload/loadfile";

  static const String getMyChallenges = "/v2/challenge/getByAuth";

  static const String voteChallenge = "/v2/challenge/vote";

  static const String replyChallenge = "/v2/challenge/reply";

  static const String submitChallenge = "/v2/challenge/submit";
}
