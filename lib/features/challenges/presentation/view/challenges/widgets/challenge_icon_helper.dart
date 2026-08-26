class ChallengeIconHelper {
  static String icon(String? type) {
    switch (type) {
      case "QuickVote":
        return "assets/images/social/challenge/quick_vote.webp";

      case "VSChallenge":
        return "assets/images/social/challenge/vs_challenge.webp";

      case "Rating":
        return "assets/images/social/challenge/rating.webp";

      case "Opinion":
        return "assets/images/social/challenge/opinion.webp";

      case "Group":
        return "assets/images/social/challenge/group.webp";

      case "Local":
        return "assets/images/social/challenge/local.webp";

      case "Business":
        return "assets/images/social/challenge/business.webp";

      default:
        return "assets/images/social/challenge/quick_vote.webp";
    }
  }
}
