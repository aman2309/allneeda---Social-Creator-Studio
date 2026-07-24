import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/features/challenges/data/challenge_service.dart';
import 'package:mr_amani_customer_app/features/challenges/models/create_challenge_request.dart';
import 'package:mr_amani_customer_app/features/challenges/models/challenge_model.dart';
import 'package:mr_amani_customer_app/features/challenges/models/create_group_request.dart';
import 'package:mr_amani_customer_app/features/challenges/models/group_response.dart';
import 'package:mr_amani_customer_app/features/challenges/models/my_challenge_model.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/widgets/privacy_bottom_sheet.dart';

import '../view/challenges/widgets/more_options_bottom_sheet.dart';

enum ChallengeType {
  quickVote,
  vsChallenge,
  rating,
  opinion,
  group,
  local,
  business,
}

enum VsChallengeCategory { foodBattle, fashionFaceOff, custom }

class ChallengeController extends GetxController {
  final ChallengeService service = ChallengeService();

  RxBool isDraftLoading = false.obs;
  RxBool isPostLoading = false.obs;

  Rxn<ChallengeData> createdChallenge = Rxn<ChallengeData>();

  RxString errorMessage = "".obs;

  final ImagePicker picker = ImagePicker();

  /// ---------- Quick Vote ----------

  final RxString coverImage = "".obs;

  final Rx<File?> selectedImage = Rx<File?>(null);

  final RxBool isUploadingImage = false.obs;

  /// ---------- VS Challenge ----------

  final Rx<File?> vsImage1 = Rx<File?>(null);
  final Rx<File?> vsImage2 = Rx<File?>(null);

  final RxString vsImage1Url = "".obs;
  final RxString vsImage2Url = "".obs;

  final RxBool isUploadingVsImage1 = false.obs;
  final RxBool isUploadingVsImage2 = false.obs;

  final TextEditingController vsTitle1Controller = TextEditingController();

  final TextEditingController vsTitle2Controller = TextEditingController();

  /// VS Caption
  final TextEditingController vsCaptionController = TextEditingController();

  /// VS Hashtag
  final TextEditingController vsHashtagController = TextEditingController();

  /// ---------- Rating ----------

  final TextEditingController ratingCaptionController = TextEditingController();

  final TextEditingController ratingHashtagController = TextEditingController();

  /// ---------- Opinion ----------

  final TextEditingController opinionCaptionController =
      TextEditingController();
  final TextEditingController opinionHashtagController =
      TextEditingController();

  /// ---------- GROUP ----------

  final TextEditingController groupNameController = TextEditingController();

  final Rx<File?> selectedGroupImage = Rx<File?>(null);

  final RxString groupCoverImage = "".obs;

  final RxBool isUploadingGroupImage = false.obs;

  final RxBool isCreatingGroup = false.obs;

  final Rxn<GroupData> createdGroup = Rxn<GroupData>();

  /// ---------- Local ----------

  final TextEditingController localTitleController = TextEditingController();

  final TextEditingController localDescriptionController =
      TextEditingController();
  final TextEditingController localHashtagController = TextEditingController();

  final TextEditingController localRulesController = TextEditingController();

  final TextEditingController rewardTitleController = TextEditingController();

  final TextEditingController rewardUsageController = TextEditingController();

  final RxBool hasReward = false.obs;

  /// ---------- BUSINESS ----------
  final TextEditingController businessTitleController = TextEditingController();
  final TextEditingController businessHashtagController =
      TextEditingController();

  /// Duration UI
  final RxString selectedDuration = "".obs;

  /// Duration API VALUE
  final RxString selectedDurationApi = "".obs;

  /// Cross Posting
  final RxBool crossPost = false.obs;

  final Rx<PostMoreOptions> moreOptions = const PostMoreOptions().obs;

  final Rx<PostPrivacy> postPrivacy = PostPrivacy.everyone.obs;

  /// Vote Section
  RxBool isVoteLoading = false.obs;
  RxMap<String, dynamic> latestVote = <String, dynamic>{}.obs;

  final RxString voteMessage = "".obs;

  final RxInt selectedRating = 0.obs;

  final RxBool ratingSubmitted = false.obs;

  final RxBool isReplySubmitting = false.obs;

  final RxString replyMessage = "".obs;

  final RxBool isSubmitLoading = false.obs;

  final RxString submitMessage = "".obs;
  /// Manage Challenges
  final RxBool isManageLoading = false.obs;

  final RxList<MyChallengeModel> myChallenges = <MyChallengeModel>[].obs;

  final RxString manageError = "".obs;

  /// Duration List
  final List<Map<String, String>> durationItems = [
    {"title": "1 day", "value": "1_day"},
    {"title": "2 days", "value": "2_days"},
    {"title": "3 days", "value": "3_days"},
    {"title": "4 days", "value": "4_days"},
    {"title": "7 days", "value": "7_days"},
  ];

  void selectDuration(Map<String, String> item) {
    selectedDuration.value = item["title"]!;

    selectedDurationApi.value = item["value"]!;

    print("═══════════════════════════════");
    print("VS DURATION");
    print(selectedDuration.value);
    print(selectedDurationApi.value);
    print("═══════════════════════════════");
  }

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
      } else {}
    } catch (e) {
      print(e);
    } finally {
      isUploadingImage.value = false;
    }
  }

  Future<void> pickVsImage(int index, ImageSource source) async {
    try {
      final picked = await picker.pickImage(source: source, imageQuality: 80);

      if (picked == null) return;
      final file = File(picked.path);

      if (index == 1) {
        vsImage1.value = file;
      } else {
        vsImage2.value = file;
      }

      await uploadVsImage(index);
    } catch (e) {
      print(e);
    }
  }

  Future<void> uploadVsImage(int index) async {
    try {
      File? file;
      if (index == 1) {
        file = vsImage1.value;
        isUploadingVsImage1.value = true;
      } else {
        file = vsImage2.value;
        isUploadingVsImage2.value = true;
      }
      if (file == null) return;
      final token = await TokenStorage.getAccessToken();
      final url = await service.uploadImage(file: file, token: token);

      if (url != null) {
        if (index == 1) {
          vsImage1Url.value = url;
        } else {
          vsImage2Url.value = url;
        }
      }
    } catch (e) {
      print(e);
    } finally {
      if (index == 1) {
        isUploadingVsImage1.value = false;
      } else {
        isUploadingVsImage2.value = false;
      }
    }
  }

  void removeVsImage(int index) {
    if (index == 1) {
      vsImage1.value = null;
      vsImage1Url.value = "";
    } else {
      vsImage2.value = null;
      vsImage2Url.value = "";
    }
  }

  Future<void> pickGroupImage(ImageSource source) async {
    try {
      final XFile? picked = await picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (picked == null) return;

      selectedGroupImage.value = File(picked.path);

      await uploadGroupImage();
    } catch (e) {
      debugPrint("Group Pick Image Error : $e");
    }
  }

  Future<void> uploadGroupImage() async {
    try {
      if (selectedGroupImage.value == null) return;

      isUploadingGroupImage.value = true;

      final token = await TokenStorage.getAccessToken();

      final url = await service.uploadImage(
        file: selectedGroupImage.value!,
        token: token,
      );

      if (url != null) {
        groupCoverImage.value = url;
      }
    } catch (e) {
      debugPrint("Group Upload Error : $e");
    } finally {
      isUploadingGroupImage.value = false;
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

      if (!response.success) {
        errorMessage.value = response.message ?? "Something went wrong";
        return false;
      }

      createdChallenge.value = response.data;

      /// IMPORTANT
      clearAll();

      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isDraftLoading.value = false;
      isPostLoading.value = false;
    }
  }

  Future<bool> createGroup() async {
    try {
      isCreatingGroup.value = true;

      final token = await TokenStorage.getAccessToken();

      final request = CreateGroupRequest(
        name: groupNameController.text.trim(),
        coverImage: groupCoverImage.value,
      );

      final response = await service.createGroup(
        request: request,
        token: token,
      );

      if (!response.success) {
        errorMessage.value = response.message;
        return false;
      }

      createdGroup.value = response.data;

      clearGroup();

      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isCreatingGroup.value = false;
    }
  }

  Future<void> fetchMyChallenges({int page = 1, int limit = 20}) async {
    try {
      isManageLoading.value = true;
      manageError.value = "";

      final token = await TokenStorage.getAccessToken();

      final response = await service.getMyChallenges(
        page: page,
        limit: limit,
        token: token,
      );

      final result = MyChallengeResponse.fromJson(response.data);

      if (!result.success) {
        manageError.value = result.message ?? "Something went wrong";
        return;
      }

      myChallenges.assignAll(result.data);
    } catch (e) {
      manageError.value = e.toString();
    } finally {
      isManageLoading.value = false;
    }
  }

  Future<bool> voteChallenge({
    required int challengeId,
    required int optionIndex,
  }) async {
    try {
      isVoteLoading.value = true;
      voteMessage.value = "";

      final token = await TokenStorage.getAccessToken();

      final response = await service.voteChallenge(
        challengeId: challengeId,
        optionIndex: optionIndex,
        token: token,
      );


      final body = Map<String, dynamic>.from(response.data);

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          body["success"] == true) {
        latestVote.value = body;

        voteMessage.value =
            body["message"]?.toString() ?? "Vote Submitted";

        debugPrint("Message : ${voteMessage.value}");

        return true;
      }

      voteMessage.value =
          body["message"]?.toString() ?? "Something went wrong";

      debugPrint("Message : ${voteMessage.value}");

      return false;
    } catch (e, s) {
      voteMessage.value = "Something went wrong";


      return false;
    } finally {
      isVoteLoading.value = false;
    }
  }

  Future<bool> voteVsChallenge({
    required int challengeId,
    required int selectedIndex,
  }) async {
    try {
      isVoteLoading.value = true;
      voteMessage.value = "";

      final token = await TokenStorage.getAccessToken();

      final response = await service.voteVsChallenge(
        challengeId: challengeId,
        vsChoice: selectedIndex == 0 ? "item1" : "item2",
        token: token,
      );

      final body = response.data as Map<String, dynamic>;

      // if (response.statusCode == 200 && body["success"] == true) {
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          body["success"] == true) {
        latestVote.value = Map<String, dynamic>.from(body);
        voteMessage.value = "Vote Submitted";
        return true;
      }

      voteMessage.value =
          body["message"]?.toString() ?? "Something went wrong";

      return false;
    } catch (e) {
      voteMessage.value = "Something went wrong";
      return false;
    } finally {
      isVoteLoading.value = false;
    }
  }

  Future<bool> voteRatingChallenge({
    required int challengeId,
    required int starRating,
  }) async {
    try {
      if (ratingSubmitted.value) {
        return false;
      }

      isVoteLoading.value = true;
      voteMessage.value = "";

      final token = await TokenStorage.getAccessToken();

      final response = await service.voteRatingChallenge(
        challengeId: challengeId,
        starRating: starRating,
        token: token,
      );

      final body = Map<String, dynamic>.from(response.data);

      if ((response.statusCode == 200 ||
          response.statusCode == 201) &&
          body["success"] == true) {

        latestVote.value = body;

        selectedRating.value = starRating;

        ratingSubmitted.value = true;

        voteMessage.value =
            body["message"]?.toString() ?? "";

        return true;
      }

      /// Already voted
      if (body["message"]
          ?.toString()
          .toLowerCase()
          .contains("already voted") ==
          true) {

        ratingSubmitted.value = true;

        voteMessage.value =
            body["message"].toString();

        return false;
      }

      voteMessage.value =
          body["message"]?.toString() ??
              "Something went wrong";

      return false;
    } catch (e) {
      voteMessage.value = "Something went wrong";
      return false;
    } finally {
      isVoteLoading.value = false;
    }
  }

  Future<String?> uploadImage(File file) async {
    try {
      isUploadingImage.value = true;

      final token = await TokenStorage.getAccessToken();

      final url = await service.uploadImage(
        file: file,
        token: token,
      );

      return url;
    } catch (e) {
      debugPrint("Upload Error: $e");
      return null;
    } finally {
      isUploadingImage.value = false;
    }
  }


  Future<bool> replyChallenge({
    required int challengeId,
    required String replyType,
    String? textContent,
    String? mediaUrl,
  }) async {
    try {
      isReplySubmitting.value = true;

      final token = await TokenStorage.getAccessToken();

      final response = await service.replyChallenge(
        challengeId: challengeId,
        replyType: replyType,
        textContent: textContent,
        mediaUrl: mediaUrl,
        token: token,
      );

      final body = response.data;

      if ((response.statusCode == 200 ||
          response.statusCode == 201) &&
          body["success"] == true) {
        replyMessage.value = body["message"] ?? "";

        return true;
      }

      replyMessage.value =
          body["message"]?.toString() ??
              "Something went wrong";

      return false;
    } catch (e) {
      replyMessage.value = e.toString();
      return false;
    } finally {
      isReplySubmitting.value = false;
    }
  }

  Future<bool> submitChallenge({
    required int challengeId,
    required String mediaUrl,
    required String contentType,
    required String remarks,
  }) async {
    try {
      isSubmitLoading.value = true;
      submitMessage.value = "";

      final token = await TokenStorage.getAccessToken();

      final response = await service.submitChallenge(
        challengeId: challengeId,
        mediaUrl: mediaUrl,
        contentType: contentType,
        remarks: remarks,
        token: token,
      );

      final body = Map<String, dynamic>.from(response.data);

      if ((response.statusCode == 200 ||
          response.statusCode == 201) &&
          body["success"] == true) {
        submitMessage.value =
            body["message"]?.toString() ?? "";

        return true;
      }

      submitMessage.value =
          body["message"]?.toString() ??
              "Something went wrong";

      return false;
    } catch (e) {
      submitMessage.value = e.toString();
      return false;
    } finally {
      isSubmitLoading.value = false;
    }
  }

  void clearGroup() {
    groupNameController.clear();
    selectedGroupImage.value = null;
    groupCoverImage.value = "";
    createdGroup.value = null;
  }

  void clearCreatedChallenge() {
    createdChallenge.value = null;
    errorMessage.value = "";
  }

  void saveReward({required String title, required String usage}) {
    rewardTitleController.text = title.trim();
    rewardUsageController.text = usage.trim();

    hasReward.value = true;
  }

  void clearReward() {
    rewardTitleController.clear();

    rewardUsageController.clear();

    hasReward.value = false;
  }

  void removeReward() {
    clearReward();
  }

  void editReward({required String title, required String usage}) {
    rewardTitleController.text = title;

    rewardUsageController.text = usage;

    hasReward.value = true;
  }

  void clearVsChallenge() {
    vsImage1.value = null;
    vsImage2.value = null;

    vsImage1Url.value = "";
    vsImage2Url.value = "";

    vsTitle1Controller.clear();
    vsTitle2Controller.clear();

    vsCaptionController.clear();
    vsHashtagController.clear();

    selectedDuration.value = "";
    selectedDurationApi.value = "";

    crossPost.value = false;
  }

  void clearQuickVote() {
    coverImage.value = "";
    selectedImage.value = null;
  }

  void clearAll() {
    /// Quick Vote
    clearQuickVote();

    /// VS Challenge
    clearVsChallenge();
    clearReward();
    clearGroup();

    /// Response
    clearCreatedChallenge();

    /// Reset options
    moreOptions.value = const PostMoreOptions();
    postPrivacy.value = PostPrivacy.everyone;

    errorMessage.value = "";
  }

  @override
  void onClose() {
    groupNameController.dispose();
    vsTitle1Controller.dispose();
    vsTitle2Controller.dispose();

    vsCaptionController.dispose();
    vsHashtagController.dispose();

    super.onClose();
  }
}
