
class ChallengeApiConstants {
  // static String get baseUrl => AppConstants.apiV2BaseUrl;
  static String get baseUrl =>
      "https://api-dev.allneeda.com/social/api/";

  static String get uploadBaseUrl =>
      "https://api-dev.allneeda.com/auth/api/";

  static const String createChallenge =
      "/v2/challenge/create";

  static const createGroup =
      "/v2/challengeGroup/create";

  static const String uploadImage =
      "/v2/upload/loadfile";

  static const String getMyChallenges =
      "/v2/challenge/getByAuth";
}