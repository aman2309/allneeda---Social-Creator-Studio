import '../repositories/live_repository.dart';

class PublishLiveReplayUseCase {
  final SocialMediaLiveRepository repository;

  PublishLiveReplayUseCase(this.repository);

  Future<bool> call({
    required String liveId,
    String? localFilePath,
    String? title,
    String? description,
  }) {
    return repository.publishLiveReplay(
      liveId: liveId,
      localFilePath: localFilePath,
      title: title,
      description: description,
    );
  }
}
