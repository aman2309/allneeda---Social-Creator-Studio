import '../repositories/live_repository.dart';

class StopLiveCompositeRecordingUseCase {
  final SocialMediaLiveRepository _repository;

  StopLiveCompositeRecordingUseCase(this._repository);

  Future<bool> call({required String liveId}) async {
    return _repository.stopCloudRecording(liveId: liveId);
  }
}
