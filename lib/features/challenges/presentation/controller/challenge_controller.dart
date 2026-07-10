import 'dart:io';

import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/features/challenges/data/challenge_service.dart';
import 'package:mr_amani_customer_app/features/challenges/models/create_challenge_request.dart';
import 'package:mr_amani_customer_app/features/challenges/models/challenge_model.dart';

class ChallengeController extends GetxController {
  final ChallengeService service = ChallengeService();

  RxBool isDraftLoading = false.obs;
  RxBool isPostLoading = false.obs;

  Rxn<ChallengeData> createdChallenge = Rxn<ChallengeData>();

  RxString errorMessage = "".obs;

  final RxString coverImage = "".obs;

  final ImagePicker picker = ImagePicker();

  Rx<File?> selectedImage = Rx<File?>(null);

  RxBool isUploadingImage = false.obs;

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? picked = await picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (picked == null) {
        print("❌ User cancelled");
        return;
      }

      selectedImage.value = File(picked.path);

      print("📷 Image Selected");
      print(selectedImage.value!.path);

      await uploadSelectedImage();
    } catch (e) {
      print("❌ Pick Image Error");
      print(e);
    }
  }

  Future<void> uploadSelectedImage() async {
    try {
      if (selectedImage.value == null) return;

      isUploadingImage.value = true;

      final token = await TokenStorage.getAccessToken();

      final url = await service.uploadImage(
        file: selectedImage.value!,
        token: token,
      );

      if (url != null) {
        coverImage.value = url;
      } else {


      }
    } catch (e) {
      print(e);
    } finally {
      isUploadingImage.value = false;
    }
  }
  Future<bool> createChallenge(
      CreateChallengeRequest request, {
        bool isDraft = false,
      }) async {
    try {
      if (isDraft) {
        isDraftLoading.value = true;
      } else {
        isPostLoading.value = true;
      }
      errorMessage.value = "";

      final token = await TokenStorage.getAccessToken();

      final response = await service.createChallenge(
        request: request,
        token: token,
      );

      if (response.success) {

        createdChallenge.value = response.data;
        return true;
      }

      errorMessage.value = response.message ?? "Something went wrong";
      return false;

    } catch (e) {
      errorMessage.value = e.toString();
      return false;

    } finally {

      if (isDraft) {
        isDraftLoading.value = false;
      } else {
        isPostLoading.value = false;
      }
    }
  }

  void clearCreatedChallenge() {
    createdChallenge.value = null;
    errorMessage.value = "";
  }
}