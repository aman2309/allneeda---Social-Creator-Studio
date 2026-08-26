import '../repositories/live_repository.dart';

class DiscardLiveRecordingUseCase {
  final SocialMediaLiveRepository repository;

  DiscardLiveRecordingUseCase(this.repository);

  Future<bool> call({required String liveId}) {
    return repository.discardLiveRecording(liveId: liveId);
  }
}
