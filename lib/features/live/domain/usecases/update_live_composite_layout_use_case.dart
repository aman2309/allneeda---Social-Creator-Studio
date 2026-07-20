import '../repositories/live_repository.dart';

class UpdateLiveCompositeLayoutUseCase {
  final SocialMediaLiveRepository _repository;

  UpdateLiveCompositeLayoutUseCase(this._repository);

  Future<void> call({required String liveId}) async {
    // This is a placeholder. Usually the backend updates the layout
    // automatically based on the participant registry events.
    // If a manual trigger is needed, it would be called here.
  }
}
