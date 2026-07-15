import 'package:get/get.dart';
import 'package:mr_amani_customer_app/core/validation/validation_model.dart';


class ValidationController extends GetxController {

  final ValidationModel errors = ValidationModel();

  void clearAll() {
    errors.clear();
    update();
  }

  void clearImage() {
    errors.image = null;
    update();
  }

  void clearImage1() {
    errors.image1 = null;
    update();
  }

  void clearImage2() {
    errors.image2 = null;
    update();
  }

  void clearTitle() {
    errors.title = null;
    update();
  }

  void clearTitle1() {
    errors.title1 = null;
    update();
  }

  void clearTitle2() {
    errors.title2 = null;
    update();
  }

  void clearQuestion() {
    errors.question = null;
    update();
  }

  void clearDescription() {
    errors.description = null;
    update();
  }

  void clearCaption() {
    errors.caption = null;
    update();
  }

  void clearOption() {
    errors.option = null;
    update();
  }

  void clearReward() {
    errors.reward = null;
    update();
  }

  void clearRules() {
    errors.rules = null;
    update();
  }

  void clearDuration() {
    errors.duration = null;
    update();
  }

  void clearGroupName() {
    errors.groupName = null;
    update();
  }
}