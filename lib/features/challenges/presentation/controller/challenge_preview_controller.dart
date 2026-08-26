import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/challenge_preview/challenge_preview_model.dart';

class ChallengePreviewController extends ChangeNotifier {
  ChallengePreviewModel? _preview;

  ChallengePreviewModel? get preview => _preview;

  ChallengePreviewModel? get data => _preview;

  void setPreview(ChallengePreviewModel model) {
    _preview = model;
    notifyListeners();
  }

  void clearPreview() {
    _preview = null;
    notifyListeners();
  }
}
