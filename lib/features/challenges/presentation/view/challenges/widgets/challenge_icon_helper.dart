class ChallengeIconHelper {
  static String icon(String? type) {
    switch (type) {
      case "QuickVote":
        return "assets/images/social/challenge/quick_vote.png";

      case "VSChallenge":
        return "assets/images/social/challenge/vs_challenge.png";

      case "Rating":
        return "assets/images/social/challenge/rating.png";

      case "Opinion":
        return "assets/images/social/challenge/opinion.png";

      case "Group":
        return "assets/images/social/challenge/group.png";

      case "Local":
        return "assets/images/social/challenge/local.png";

      case "Business":
        return "assets/images/social/challenge/business.png";

      default:
        return "assets/images/social/challenge/quick_vote.png";
    }
  }
}
