import '../repositories/live_repository.dart';

class StartLiveCompositeRecordingUseCase {
  final SocialMediaLiveRepository _repository;

  StartLiveCompositeRecordingUseCase(this._repository);

  Future<String?> call({
    required String liveId,
    required String channelName,
    required int hostAgoraUid,
  }) async {
    return _repository.startCloudRecording(
      liveId: liveId,
      channelName: channelName,
      hostAgoraUid: hostAgoraUid,
    );
  }
}
