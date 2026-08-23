class SendLiveLikeRequest {
  final int socialMediaLiveId;
  final bool status;

  SendLiveLikeRequest({required this.socialMediaLiveId, required this.status});

  Map<String, dynamic> toJson() {
    return {'SocialMedia_Live_id': socialMediaLiveId, 'Status': status};
  }
}
