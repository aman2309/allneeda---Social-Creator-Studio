import 'package:get/get.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/challenge_preview/challenge_preview_model.dart';

class ChallengePreviewController extends GetxController {
  final Rxn<ChallengePreviewModel> preview = Rxn<ChallengePreviewModel>();

  void setPreview(ChallengePreviewModel model) {
    preview.value = model;
  }

  ChallengePreviewModel? get data => preview.value;

  void clearPreview() {
    preview.value = null;
  }
}
