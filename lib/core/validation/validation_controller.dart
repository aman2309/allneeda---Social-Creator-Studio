import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/core/validation/validation_model.dart';

class ValidationController extends ChangeNotifier {
  final ValidationModel errors = ValidationModel();

  /// Rebuilds widgets listening to this controller after direct error mutation.
  void refreshErrors() => notifyListeners();

  void clearAll() {
    errors.clear();
    notifyListeners();
  }

  void clearImage() {
    errors.image = null;
    notifyListeners();
  }

  void clearImage1() {
    errors.image1 = null;
    notifyListeners();
  }

  void clearImage2() {
    errors.image2 = null;
    notifyListeners();
  }

  void clearTitle() {
    errors.title = null;
    notifyListeners();
  }

  void clearTitle1() {
    errors.title1 = null;
    notifyListeners();
  }

  void clearTitle2() {
    errors.title2 = null;
    notifyListeners();
  }

  void clearQuestion() {
    errors.question = null;
    notifyListeners();
  }

  void clearDescription() {
    errors.description = null;
    notifyListeners();
  }

  void clearCaption() {
    errors.caption = null;
    notifyListeners();
  }

  void clearOption() {
    errors.option = null;
    notifyListeners();
  }

  void clearReward() {
    errors.reward = null;
    notifyListeners();
  }

  void clearRules() {
    errors.rules = null;
    notifyListeners();
  }

  void clearDuration() {
    errors.duration = null;
    notifyListeners();
  }

  void clearGroupName() {
    errors.groupName = null;
    notifyListeners();
  }
}
