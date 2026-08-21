import 'dart:io';

import 'package:flutter/cupertino.dart';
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

class ChallengeController extends ChangeNotifier {
  final ChallengeService service = ChallengeService();

  bool _isDraftLoading = false;
  bool get isDraftLoading => _isDraftLoading;
  set isDraftLoading(bool value) {
    _isDraftLoading = value;
    notifyListeners();
  }

  bool _isPostLoading = false;
  bool get isPostLoading => _isPostLoading;
  set isPostLoading(bool value) {
    _isPostLoading = value;
    notifyListeners();
  }

  ChallengeData? _createdChallenge;
  ChallengeData? get createdChallenge => _createdChallenge;
  set createdChallenge(ChallengeData? value) {
    _createdChallenge = value;
    notifyListeners();
  }

  String _errorMessage = "";
  String get errorMessage => _errorMessage;
  set errorMessage(String value) {
    _errorMessage = value;
    notifyListeners();
  }

  final ImagePicker picker = ImagePicker();

  /// ---------- Quick Vote ----------

  String _coverImage = "";
  String get coverImage => _coverImage;
  set coverImage(String value) {
    _coverImage = value;
    notifyListeners();
  }

  File? _selectedImage;
  File? get selectedImage => _selectedImage;
  set selectedImage(File? value) {
    _selectedImage = value;
    notifyListeners();
  }

  bool _isUploadingImage = false;
  bool get isUploadingImage => _isUploadingImage;
  set isUploadingImage(bool value) {
    _isUploadingImage = value;
    notifyListeners();
  }

  /// ---------- VS Challenge ----------

  File? _vsImage1;
  File? get vsImage1 => _vsImage1;
  set vsImage1(File? value) {
    _vsImage1 = value;
    notifyListeners();
  }

  File? _vsImage2;
  File? get vsImage2 => _vsImage2;
  set vsImage2(File? value) {
    _vsImage2 = value;
    notifyListeners();
  }

  String _vsImage1Url = "";
  String get vsImage1Url => _vsImage1Url;
  set vsImage1Url(String value) {
    _vsImage1Url = value;
    notifyListeners();
  }

  String _vsImage2Url = "";
  String get vsImage2Url => _vsImage2Url;
  set vsImage2Url(String value) {
    _vsImage2Url = value;
    notifyListeners();
  }

  bool _isUploadingVsImage1 = false;
  bool get isUploadingVsImage1 => _isUploadingVsImage1;
  set isUploadingVsImage1(bool value) {
    _isUploadingVsImage1 = value;
    notifyListeners();
  }

  bool _isUploadingVsImage2 = false;
  bool get isUploadingVsImage2 => _isUploadingVsImage2;
  set isUploadingVsImage2(bool value) {
    _isUploadingVsImage2 = value;
    notifyListeners();
  }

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

  File? _selectedGroupImage;
  File? get selectedGroupImage => _selectedGroupImage;
  set selectedGroupImage(File? value) {
    _selectedGroupImage = value;
    notifyListeners();
  }

  String _groupCoverImage = "";
  String get groupCoverImage => _groupCoverImage;
  set groupCoverImage(String value) {
    _groupCoverImage = value;
    notifyListeners();
  }

  bool _isUploadingGroupImage = false;
  bool get isUploadingGroupImage => _isUploadingGroupImage;
  set isUploadingGroupImage(bool value) {
    _isUploadingGroupImage = value;
    notifyListeners();
  }

  bool _isCreatingGroup = false;
  bool get isCreatingGroup => _isCreatingGroup;
  set isCreatingGroup(bool value) {
    _isCreatingGroup = value;
    notifyListeners();
  }

  GroupData? _createdGroup;
  GroupData? get createdGroup => _createdGroup;
  set createdGroup(GroupData? value) {
    _createdGroup = value;
    notifyListeners();
  }

  /// ---------- Local ----------

  final TextEditingController localTitleController = TextEditingController();

  final TextEditingController localDescriptionController =
      TextEditingController();
  final TextEditingController localHashtagController = TextEditingController();

  final TextEditingController localRulesController = TextEditingController();

  final TextEditingController rewardTitleController = TextEditingController();

  final TextEditingController rewardUsageController = TextEditingController();

  bool _hasReward = false;
  bool get hasReward => _hasReward;
  set hasReward(bool value) {
    _hasReward = value;
    notifyListeners();
  }

  /// ---------- BUSINESS ----------
  final TextEditingController businessTitleController = TextEditingController();
  final TextEditingController businessHashtagController =
      TextEditingController();

  /// Duration UI
  String _selectedDuration = "";
  String get selectedDuration => _selectedDuration;
  set selectedDuration(String value) {
    _selectedDuration = value;
    notifyListeners();
  }

  /// Duration API VALUE
  String _selectedDurationApi = "";
  String get selectedDurationApi => _selectedDurationApi;
  set selectedDurationApi(String value) {
    _selectedDurationApi = value;
    notifyListeners();
  }

  /// Cross Posting
  bool _crossPost = false;
  bool get crossPost => _crossPost;
  set crossPost(bool value) {
    _crossPost = value;
    notifyListeners();
  }

  PostMoreOptions _moreOptions = const PostMoreOptions();
  PostMoreOptions get moreOptions => _moreOptions;
  set moreOptions(PostMoreOptions value) {
    _moreOptions = value;
    notifyListeners();
  }

  PostPrivacy _postPrivacy = PostPrivacy.everyone;
  PostPrivacy get postPrivacy => _postPrivacy;
  set postPrivacy(PostPrivacy value) {
    _postPrivacy = value;
    notifyListeners();
  }

  /// Vote Section
  bool _isVoteLoading = false;
  bool get isVoteLoading => _isVoteLoading;
  set isVoteLoading(bool value) {
    _isVoteLoading = value;
    notifyListeners();
  }

  Map<String, dynamic> _latestVote = <String, dynamic>{};
  Map<String, dynamic> get latestVote => _latestVote;
  set latestVote(Map<String, dynamic> value) {
    _latestVote = value;
    notifyListeners();
  }

  String _voteMessage = "";
  String get voteMessage => _voteMessage;
  set voteMessage(String value) {
    _voteMessage = value;
    notifyListeners();
  }

  int _selectedRating = 0;
  int get selectedRating => _selectedRating;
  set selectedRating(int value) {
    _selectedRating = value;
    notifyListeners();
  }

  bool _ratingSubmitted = false;
  bool get ratingSubmitted => _ratingSubmitted;
  set ratingSubmitted(bool value) {
    _ratingSubmitted = value;
    notifyListeners();
  }

  bool _isReplySubmitting = false;
  bool get isReplySubmitting => _isReplySubmitting;
  set isReplySubmitting(bool value) {
    _isReplySubmitting = value;
    notifyListeners();
  }

  String _replyMessage = "";
  String get replyMessage => _replyMessage;
  set replyMessage(String value) {
    _replyMessage = value;
    notifyListeners();
  }

  bool _isSubmitLoading = false;
  bool get isSubmitLoading => _isSubmitLoading;
  set isSubmitLoading(bool value) {
    _isSubmitLoading = value;
    notifyListeners();
  }

  String _submitMessage = "";
  String get submitMessage => _submitMessage;
  set submitMessage(String value) {
    _submitMessage = value;
    notifyListeners();
  }

  /// Manage Challenges
  bool _isManageLoading = false;
  bool get isManageLoading => _isManageLoading;
  set isManageLoading(bool value) {
    _isManageLoading = value;
    notifyListeners();
  }

  List<MyChallengeModel> _myChallenges = <MyChallengeModel>[];
  List<MyChallengeModel> get myChallenges => _myChallenges;

  String _manageError = "";
  String get manageError => _manageError;
  set manageError(String value) {
    _manageError = value;
    notifyListeners();
  }

  /// Duration List
  final List<Map<String, String>> durationItems = [
    {"title": "1 day", "value": "1_day"},
    {"title": "2 days", "value": "2_days"},
    {"title": "3 days", "value": "3_days"},
    {"title": "4 days", "value": "4_days"},
    {"title": "7 days", "value": "7_days"},
  ];

  void selectDuration(Map<String, String> item) {
    selectedDuration = item["title"]!;

    selectedDurationApi = item["value"]!;

    print("═══════════════════════════════");
    print("VS DURATION");
    print(selectedDuration);
    print(selectedDurationApi);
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

      selectedImage = File(picked.path);

      print("📷 Image Selected");
      print(selectedImage!.path);

      await uploadSelectedImage();
    } catch (e) {
      print("❌ Pick Image Error");
      print(e);
    }
  }

  Future<void> uploadSelectedImage() async {
    try {
      if (selectedImage == null) return;

      isUploadingImage = true;

      final token = await TokenStorage.getAccessToken();

      final url = await service.uploadImage(
        file: selectedImage!,
        token: token,
      );

      if (url != null) {
        coverImage = url;
      } else {}
    } catch (e) {
      print(e);
    } finally {
      isUploadingImage = false;
    }
  }

  Future<void> pickVsImage(int index, ImageSource source) async {
    try {
      final picked = await picker.pickImage(source: source, imageQuality: 80);

      if (picked == null) return;
      final file = File(picked.path);

      if (index == 1) {
        vsImage1 = file;
      } else {
        vsImage2 = file;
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
        file = vsImage1;
        isUploadingVsImage1 = true;
      } else {
        file = vsImage2;
        isUploadingVsImage2 = true;
      }
      if (file == null) return;
      final token = await TokenStorage.getAccessToken();
      final url = await service.uploadImage(file: file, token: token);

      if (url != null) {
        if (index == 1) {
          vsImage1Url = url;
        } else {
          vsImage2Url = url;
        }
      }
    } catch (e) {
      print(e);
    } finally {
      if (index == 1) {
        isUploadingVsImage1 = false;
      } else {
        isUploadingVsImage2 = false;
      }
    }
  }

  void removeVsImage(int index) {
    if (index == 1) {
      vsImage1 = null;
      vsImage1Url = "";
    } else {
      vsImage2 = null;
      vsImage2Url = "";
    }
  }

  Future<void> pickGroupImage(ImageSource source) async {
    try {
      final XFile? picked = await picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (picked == null) return;

      selectedGroupImage = File(picked.path);

      await uploadGroupImage();
    } catch (e) {
      debugPrint("Group Pick Image Error : $e");
    }
  }

  Future<void> uploadGroupImage() async {
    try {
      if (selectedGroupImage == null) return;

      isUploadingGroupImage = true;

      final token = await TokenStorage.getAccessToken();

      final url = await service.uploadImage(
        file: selectedGroupImage!,
        token: token,
      );

      if (url != null) {
        groupCoverImage = url;
      }
    } catch (e) {
      debugPrint("Group Upload Error : $e");
    } finally {
      isUploadingGroupImage = false;
    }
  }

  Future<bool> createChallenge(
    CreateChallengeRequest request, {
    bool isDraft = false,
  }) async {
    try {
      if (isDraft) {
        isDraftLoading = true;
      } else {
        isPostLoading = true;
      }

      errorMessage = "";

      final token = await TokenStorage.getAccessToken();

      final response = await service.createChallenge(
        request: request,
        token: token,
      );

      if (!response.success) {
        errorMessage = response.message ?? "Something went wrong";
        return false;
      }

      createdChallenge = response.data;

      /// IMPORTANT
      clearAll();

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isDraftLoading = false;
      isPostLoading = false;
    }
  }

  Future<bool> createGroup() async {
    try {
      isCreatingGroup = true;

      final token = await TokenStorage.getAccessToken();

      final request = CreateGroupRequest(
        name: groupNameController.text.trim(),
        coverImage: groupCoverImage,
      );

      final response = await service.createGroup(
        request: request,
        token: token,
      );

      if (!response.success) {
        errorMessage = response.message;
        return false;
      }

      createdGroup = response.data;

      clearGroup();

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isCreatingGroup = false;
    }
  }

  Future<void> fetchMyChallenges({int page = 1, int limit = 20}) async {
    try {
      isManageLoading = true;
      manageError = "";

      final token = await TokenStorage.getAccessToken();

      final response = await service.getMyChallenges(
        page: page,
        limit: limit,
        token: token,
      );

      final result = MyChallengeResponse.fromJson(response.data);

      if (!result.success) {
        manageError = result.message ?? "Something went wrong";
        return;
      }

      _myChallenges = result.data;
      notifyListeners();
    } catch (e) {
      manageError = e.toString();
    } finally {
      isManageLoading = false;
    }
  }

  Future<bool> voteChallenge({
    required int challengeId,
    required int optionIndex,
  }) async {
    try {
      isVoteLoading = true;
      voteMessage = "";

      final token = await TokenStorage.getAccessToken();

      final response = await service.voteChallenge(
        challengeId: challengeId,
        optionIndex: optionIndex,
        token: token,
      );

      final body = Map<String, dynamic>.from(response.data);

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          body["success"] == true) {
        latestVote = body;

        voteMessage = body["message"]?.toString() ?? "Vote Submitted";

        debugPrint("Message : $voteMessage");

        return true;
      }

      voteMessage = body["message"]?.toString() ?? "Something went wrong";

      debugPrint("Message : $voteMessage");

      return false;
    } catch (e) {
      voteMessage = "Something went wrong";

      return false;
    } finally {
      isVoteLoading = false;
    }
  }

  Future<bool> voteVsChallenge({
    required int challengeId,
    required int selectedIndex,
  }) async {
    try {
      isVoteLoading = true;
      voteMessage = "";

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
        latestVote = Map<String, dynamic>.from(body);
        voteMessage = "Vote Submitted";
        return true;
      }

      voteMessage = body["message"]?.toString() ?? "Something went wrong";

      return false;
    } catch (e) {
      voteMessage = "Something went wrong";
      return false;
    } finally {
      isVoteLoading = false;
    }
  }

  Future<bool> voteRatingChallenge({
    required int challengeId,
    required int starRating,
  }) async {
    try {
      if (ratingSubmitted) {
        return false;
      }

      isVoteLoading = true;
      voteMessage = "";

      final token = await TokenStorage.getAccessToken();

      final response = await service.voteRatingChallenge(
        challengeId: challengeId,
        starRating: starRating,
        token: token,
      );

      final body = Map<String, dynamic>.from(response.data);

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          body["success"] == true) {
        latestVote = body;

        selectedRating = starRating;

        ratingSubmitted = true;

        voteMessage = body["message"]?.toString() ?? "";

        return true;
      }

      /// Already voted
      if (body["message"]?.toString().toLowerCase().contains("already voted") ==
          true) {
        ratingSubmitted = true;

        voteMessage = body["message"].toString();

        return false;
      }

      voteMessage = body["message"]?.toString() ?? "Something went wrong";

      return false;
    } catch (e) {
      voteMessage = "Something went wrong";
      return false;
    } finally {
      isVoteLoading = false;
    }
  }

  Future<String?> uploadImage(File file) async {
    try {
      isUploadingImage = true;

      final token = await TokenStorage.getAccessToken();

      final url = await service.uploadImage(file: file, token: token);

      return url;
    } catch (e) {
      debugPrint("Upload Error: $e");
      return null;
    } finally {
      isUploadingImage = false;
    }
  }

  Future<bool> replyChallenge({
    required int challengeId,
    required String replyType,
    String? textContent,
    String? mediaUrl,
  }) async {
    try {
      isReplySubmitting = true;

      final token = await TokenStorage.getAccessToken();

      final response = await service.replyChallenge(
        challengeId: challengeId,
        replyType: replyType,
        textContent: textContent,
        mediaUrl: mediaUrl,
        token: token,
      );

      final body = response.data;

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          body["success"] == true) {
        replyMessage = body["message"] ?? "";

        return true;
      }

      replyMessage = body["message"]?.toString() ?? "Something went wrong";

      return false;
    } catch (e) {
      replyMessage = e.toString();
      return false;
    } finally {
      isReplySubmitting = false;
    }
  }

  Future<bool> submitChallenge({
    required int challengeId,
    required String mediaUrl,
    required String contentType,
    required String remarks,
  }) async {
    try {
      isSubmitLoading = true;
      submitMessage = "";

      final token = await TokenStorage.getAccessToken();

      final response = await service.submitChallenge(
        challengeId: challengeId,
        mediaUrl: mediaUrl,
        contentType: contentType,
        remarks: remarks,
        token: token,
      );

      final body = Map<String, dynamic>.from(response.data);

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          body["success"] == true) {
        submitMessage = body["message"]?.toString() ?? "";

        return true;
      }

      submitMessage = body["message"]?.toString() ?? "Something went wrong";

      return false;
    } catch (e) {
      submitMessage = e.toString();
      return false;
    } finally {
      isSubmitLoading = false;
    }
  }

  void clearGroup() {
    groupNameController.clear();
    selectedGroupImage = null;
    groupCoverImage = "";
    createdGroup = null;
  }

  void clearCreatedChallenge() {
    createdChallenge = null;
    errorMessage = "";
  }

  void saveReward({required String title, required String usage}) {
    rewardTitleController.text = title.trim();
    rewardUsageController.text = usage.trim();

    hasReward = true;
  }

  void clearReward() {
    rewardTitleController.clear();

    rewardUsageController.clear();

    hasReward = false;
  }

  void removeReward() {
    clearReward();
  }

  void editReward({required String title, required String usage}) {
    rewardTitleController.text = title;

    rewardUsageController.text = usage;

    hasReward = true;
  }

  void clearVsChallenge() {
    vsImage1 = null;
    vsImage2 = null;

    vsImage1Url = "";
    vsImage2Url = "";

    vsTitle1Controller.clear();
    vsTitle2Controller.clear();

    vsCaptionController.clear();
    vsHashtagController.clear();

    selectedDuration = "";
    selectedDurationApi = "";

    crossPost = false;
  }

  void clearQuickVote() {
    coverImage = "";
    selectedImage = null;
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
    moreOptions = const PostMoreOptions();
    postPrivacy = PostPrivacy.everyone;

    errorMessage = "";
  }

  @override
  void dispose() {
    groupNameController.dispose();
    vsTitle1Controller.dispose();
    vsTitle2Controller.dispose();

    vsCaptionController.dispose();
    vsHashtagController.dispose();

    super.dispose();
  }
}
