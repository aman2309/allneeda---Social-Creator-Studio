import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mr_amani_customer_app/core/services/global_audio_controller.dart';
import 'package:mr_amani_customer_app/core/utils/app_dropdown.dart';
import 'package:mr_amani_customer_app/core/validation/app_validator.dart';
import 'package:mr_amani_customer_app/core/validation/validation_controller.dart';
import 'package:mr_amani_customer_app/core/validation/validation_text.dart';
import 'package:mr_amani_customer_app/features/challenges/models/create_challenge_request.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_preview_controller.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/challenge_preview/challenge_preview_model.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/challenge_preview/preview/challenge_preview_screen.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/quick_vote/widgets/image_source_bottomsheet.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/quick_vote/widgets/quick_vote_header.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_location_select_page.dart';
import 'package:mr_amani_customer_app/core/utils/location_address_formatter.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/widgets/create_post_tag_pill.dart';
import 'package:mr_amani_customer_app/core/services/permission_helper.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_song_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/post_privacy_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/tag_business_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/tag_friends_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/quick_vote/widgets/upload_image_card.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/widgets/more_options_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/widgets/privacy_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/widgets/reward_section.dart';
import 'package:mr_amani_customer_app/features/friend_requests/data/models/friend_model.dart';
import 'package:mr_amani_customer_app/features/reel_draft/data/models/reel_draft_model.dart';

/// Page for creating a post after selecting media (images or videos)
class CreateLocalChallenge extends StatefulWidget {
  const CreateLocalChallenge({
    super.key,
    this.title,
    required this.challengeType,
    this.draft,
    this.isEdit = false,
    this.reelDraftPostId,
  });

  final String? title;
  final ChallengeType challengeType;

  /// Draft Edit
  final ReelDraftModel? draft;
  final bool isEdit;
  final int? reelDraftPostId;

  @override
  State<CreateLocalChallenge> createState() => _CreateLocalChallengeState();
}

class _CreateLocalChallengeState extends State<CreateLocalChallenge> {
  /// Location from Add Location flow (address for display)
  String? _location;

  /// Location coordinates for backend GeoJSON
  double? _locationLat;
  double? _locationLng;

  /// Visibility: "Everyone can view this post", "Followers only", etc.
  String _visibility = 'Privacy setting';

  Song? _selectedSong;
  List<Friend> _taggedFriends = [];
  List<SelectedImage> _images = [];
  List<SelectedVideo> _videos = [];
  final Dio _dio = Dio();

  String? _selectedBusiness;
  String? _selectedBusinessPlaceId;
  String? _selectedBusinessName;

  List<String> _hashtags = [];
  List<String> _links = [];

  final ChallengeController controller = Get.put(ChallengeController());

  final previewController = Get.put(
    ChallengePreviewController(),
    permanent: true,
  );

  final ValidationController validation = Get.put(
    ValidationController(),
    tag: "local_challenge_validation",
  );

  Future<void> _openBusinessSheet() async {
    final result = await TagBusinessBottomSheet.show(
      context,
      initialSelectedIds: _selectedBusinessPlaceId != null
          ? <String>[_selectedBusinessPlaceId!]
          : const <String>[],
    );

    if (result == null || !mounted) return;

    final tag = result.selected.isNotEmpty
        ? result.selected.first
        : null;


    setState(() {
      _selectedBusinessPlaceId = tag?.googlePlaceId;

      _selectedBusinessName = tag?.name.trim();

      _selectedBusiness = result.displayLabel.isNotEmpty
          ? result.displayLabel
          : null;
    });
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _clearLocationIfPermissionDenied();
    });

    Future.microtask(() async {
      await GlobalAudioController.stopAll();
    });
    if (widget.isEdit && widget.draft != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fillDraftData();
      });
    }
  }

  @override
  void dispose() {
    _dio.close();
    super.dispose();
  }

  void _clearSelectedLocation() {
    _location = null;
    _locationLat = null;
    _locationLng = null;
  }

  Future<void> _clearLocationIfPermissionDenied() async {
    if (_location == null) return;
    final hasLocation = await PermissionHelper.instance
        .isLocationPermissionAllowed();
    if (!hasLocation && mounted) {
      setState(_clearSelectedLocation);
    }
  }

  void _removeTaggedFriend(Friend friend) {
    setState(() => _taggedFriends.removeWhere((f) => f.id == friend.id));
  }

  Future<void> _pickLocation() async {
    final hasLocation = await PermissionHelper.instance.checkLocationForFeature(
      context,
      featureName: 'adding a location to a post',
    );
    if (!mounted) return;
    if (!hasLocation) {
      setState(_clearSelectedLocation);
      return;
    }

    final result = await context.push<LocationSelectResult>(
      AppRoutes.socialLocationSelect,
    );
    if (result != null && mounted) {
      setState(() {
        _location = result.address;
        _locationLat = result.latitude;
        _locationLng = result.longitude;
      });
    }
  }

  Widget _buildCreatePostFormFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            if (_location == null)
              _buildActionChip(
                icon: Icons.location_on_outlined,
                label: 'Location',
                onTap: _pickLocation,
              ),

            _buildActionChip(
              icon: Icons.tag,
              label: _hashtags.isEmpty
                  ? 'Hashtag'
                  : '${_hashtags.length} hashtags',
              onTap: () {
                FocusScope.of(context).requestFocus(FocusNode());

                controller.localHashtagController.text =
                    "${controller.localHashtagController.text.trim()} #";

                controller.localHashtagController.selection =
                    TextSelection.collapsed(
                      offset: controller.localHashtagController.text.length,
                    );
              },
            ),

            _buildActionChip(
              icon: Icons.alternate_email,
              label: _taggedFriends.isEmpty
                  ? 'Mention'
                  : "${_taggedFriends.length} tagged",
              onTap: () => _showTagFriendsBottomSheet(context),
            ),

            _buildActionChip(
              icon: Icons.link,
              label: _links.isEmpty ? 'Link' : '${_links.length} links',
              onTap: _showLinkBottomSheet,
            ),
          ],
        ),
        SizedBox(height: 16.h),
        if (_location != null) ...[
          GestureDetector(
            onTap: _pickLocation,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(color: const Color(0xFF303030), width: 1),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    color: Colors.white,
                    size: 22.sp,
                  ),

                  SizedBox(width: 12.w),

                  Expanded(
                    child: Text(
                      LocationAddressFormatter.formatForDisplay(_location!),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      setState(() {
                        _clearSelectedLocation();
                      });
                    },
                    child: Padding(
                      padding: EdgeInsets.only(left: 10.w),
                      child: Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 24.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 14.h),
        ],
        if (_taggedFriends.isNotEmpty) ...[
          SizedBox(height: 8.h),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _taggedFriends
                  .map(
                    (friend) => Padding(
                      padding: EdgeInsets.only(right: 7.w),
                      child: CreatePostTagPill(
                        label: friend.fullName,
                        onRemove: () => _removeTaggedFriend(friend),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
        SizedBox(height: 15.h),

        if (_links.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _links.map((link) {
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),

                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: const Color(0xFF303030), width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.link, size: 14, color: Colors.white),
                    SizedBox(width: 6),
                    Text(
                      "Link added",
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    SizedBox(width: 6),
                    GestureDetector(
                      onTap: () {
                        _links.remove(link);
                        setState(() {});
                      },
                      child: Icon(Icons.close, size: 14, color: Colors.white),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),

        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "Title",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(
                text: " *",
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 10.h),

        TextFormField(
          controller: controller.localTitleController,
          maxLines: null,

          maxLength: 50,
          buildCounter: (
              BuildContext context, {
                required int currentLength,
                required bool isFocused,
                required int? maxLength,
              }) {
            return Text(
              "$currentLength/$maxLength",
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12.sp,
              ),
            );
          },
          onChanged: (_) {
            validation.clearTitle();
          },

          style: TextStyle(color: Colors.white, fontSize: 16.sp),

          decoration: InputDecoration(
            hintText: "Enter title here",

            hintStyle: TextStyle(color: Colors.white38, fontSize: 16.sp),

            filled: true,
            fillColor: const Color(0xff151515),

            contentPadding: EdgeInsets.symmetric(
              horizontal: 18.w,
              vertical: 16.h,
            ),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18.r),
              borderSide: BorderSide(color: const Color(0xff303030)),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18.r),
              borderSide: BorderSide(color: const Color(0xff303030)),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18.r),
              borderSide: BorderSide(color: Colors.white24),
            ),
          ),
        ),
        GetBuilder<ValidationController>(
          tag: "local_challenge_validation",
          builder: (_) {
            return ValidationText(error: validation.errors.title);
          },
        ),
        SizedBox(height: 24.h),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "Description",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(
                text: " *",
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 10.h),

        TextFormField(
          controller: controller.localDescriptionController,
          maxLength: 300,
          buildCounter: (
              BuildContext context, {
                required int currentLength,
                required bool isFocused,
                required int? maxLength,
              }) {
            return Text(
              "$currentLength/$maxLength",
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12.sp,
              ),
            );
          },
          onChanged: (_) {
            validation.clearDescription();
          },

          style: TextStyle(color: Colors.white, fontSize: 16.sp),
          maxLines: 5,

          decoration: InputDecoration(
            hintText: "Enter challenges description here",

            hintStyle: TextStyle(color: Colors.white38, fontSize: 16.sp),

            filled: true,
            fillColor: const Color(0xff151515),

            contentPadding: EdgeInsets.symmetric(
              horizontal: 18.w,
              vertical: 16.h,
            ),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18.r),
              borderSide: BorderSide(color: const Color(0xff303030)),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18.r),
              borderSide: BorderSide(color: const Color(0xff303030)),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18.r),
              borderSide: BorderSide(color: Colors.white24),
            ),
          ),
        ),
        GetBuilder<ValidationController>(
          tag: "local_challenge_validation",
          builder: (_) {
            return ValidationText(error: validation.errors.description);
          },
        ),

        SizedBox(height: 24.h),

        RewardSection(
          controller: controller,
          onRewardChanged: () {
            validation.clearReward();
          },
        ),
        GetBuilder<ValidationController>(
          tag: "local_challenge_validation",
          builder: (_) {
            return ValidationText(error: validation.errors.reward);
          },
        ),
        SizedBox(height: 24.h),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "📝 ",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(
                text: "Rules",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(
                text: " *",
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 10.h),

        TextFormField(
          controller: controller.localRulesController,
          onChanged: (_) {
            validation.clearRules();
          },

          style: TextStyle(color: Colors.white, fontSize: 16.sp),
          maxLines: 5,

          decoration: InputDecoration(
            hintText: "Write challenges rules here...",

            hintStyle: TextStyle(color: Colors.white38, fontSize: 16.sp),

            filled: true,
            fillColor: const Color(0xff151515),

            contentPadding: EdgeInsets.symmetric(
              horizontal: 18.w,
              vertical: 16.h,
            ),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18.r),
              borderSide: BorderSide(color: const Color(0xff303030)),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18.r),
              borderSide: BorderSide(color: const Color(0xff303030)),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18.r),
              borderSide: BorderSide(color: Colors.white24),
            ),
          ),
        ),
        GetBuilder<ValidationController>(
          tag: "local_challenge_validation",
          builder: (_) {
            return ValidationText(error: validation.errors.rules);
          },
        ),
        SizedBox(height: 10.h),

        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "Hashtag",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(
                text: " ",
                style: TextStyle(color: Colors.red, fontSize: 18.sp),
              ),
            ],
          ),
        ),

        SizedBox(height: 10.h),

        TextFormField(
          maxLines: null,
          controller: controller.localHashtagController,

          style: TextStyle(color: Colors.white, fontSize: 16.sp),

          decoration: InputDecoration(
            hintText: "#food #fashion",

            hintStyle: TextStyle(color: Colors.white38, fontSize: 16.sp),

            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Icon(Icons.tag, color: Colors.white70, size: 20.sp),
            ),

            prefixIconConstraints: const BoxConstraints(minWidth: 50),

            filled: true,

            fillColor: const Color(0xff151515),

            contentPadding: EdgeInsets.symmetric(
              horizontal: 18.w,
              vertical: 18.h,
            ),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18.r),
              borderSide: BorderSide(color: const Color(0xff303030)),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18.r),
              borderSide: BorderSide(color: const Color(0xff303030)),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18.r),
              borderSide: BorderSide(color: Colors.white24),
            ),
          ),
        ),

        SizedBox(height: 16.h),

        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "Duration",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(
                text: " *",
                style: TextStyle(color: Colors.red, fontSize: 18.sp),
              ),
            ],
          ),
        ),

        SizedBox(height: 10.h),
        Obx(() {
          Map<String, String>? selectedItem;

          if (controller.selectedDuration.value.isNotEmpty) {
            try {
              selectedItem = controller.durationItems.firstWhere(
                (e) => e["title"] == controller.selectedDuration.value,
              );
            } catch (_) {
              selectedItem = null;
            }
          }

          return AppDropdown<Map<String, String>>(
            items: controller.durationItems,
            value: selectedItem,
            hint: "Select challenge duration",
            maxHeight: 260.h,
            itemBuilder: (item) {
              return Text(
                item["title"] ?? "",
                style: TextStyle(color: Colors.white, fontSize: 16.sp),
              );
            },

            onChanged: (item) {
              controller.selectDuration(item);
              validation.clearDuration();
            },
          );
        }),
        GetBuilder<ValidationController>(
          tag: "local_challenge_validation",
          builder: (_) {
            return ValidationText(error: validation.errors.duration);
          },
        ),
        SizedBox(height: 15.h),
        GestureDetector(
          onTap: _openBusinessSheet,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),

            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _selectedBusiness ?? 'Tag a business',
                    style: AppTypography.bodyMedium.copyWith(
                      color: _selectedBusiness == null
                          ? Colors.white
                          : Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.white, size: 20.sp),
              ],
            ),
          ),
        ),
        SizedBox(height: 15.h),
        // Everyone can view this post (privacy)
        GestureDetector(
          onTap: () async {
            final result = await PrivacyBottomSheet.show(
              context,
              initial: controller.postPrivacy.value,
            );

            if (result != null) {
              controller.postPrivacy.value = result;

              setState(() {
                switch (result) {
                  case PostPrivacy.everyone:
                    _visibility = "Everyone";
                    break;

                  case PostPrivacy.friends:
                    _visibility = "Friends";
                    break;

                  case PostPrivacy.onlyMe:
                    _visibility = "Only you";
                    break;
                  case PostVisibility.everyone:
                    // TODO: Handle this case.
                    throw UnimplementedError();
                  case PostVisibility.friends:
                    // TODO: Handle this case.
                    throw UnimplementedError();
                  case PostVisibility.onlyYou:
                    // TODO: Handle this case.
                    throw UnimplementedError();
                }
              });
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _visibility,
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.white54, size: 24.w),
              ],
            ),
          ),
        ),
        SizedBox(height: 15.h),

        // More options
        GestureDetector(
          onTap: () async {
            final result = await MoreOptionsBottomSheet.show(
              context,
              initial: controller.moreOptions.value,
            );

            if (result != null) {
              controller.moreOptions.value = result;
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            child: Row(
              children: [
                Text(
                  'More options',
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Icon(Icons.chevron_right, color: Colors.white54, size: 24.w),
              ],
            ),
          ),
        ),
        SizedBox(height: 6.h),
      ],
    );
  }

  Widget _buildActionChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: onTap,
      child: Container(
        height: 42.h,
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        decoration: BoxDecoration(
          color: const Color(0xFF151515),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFF303030), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 14.sp),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLinkBottomSheet() {
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            ),
            child: Padding(
              padding: EdgeInsets.only(
                left: 16.w,
                right: 16.w,
                top: 12.h,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16.h,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// 🔥 DRAG HANDLE (same)
                    Center(
                      child: Container(
                        width: 40.w,
                        height: 4.h,
                        margin: EdgeInsets.only(bottom: 16.h),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                    ),

                    /// 🔥 TITLE
                    Text(
                      "Add Link",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    SizedBox(height: 14.h),

                    /// 🔥 INPUT BOX (EXACT SAME STYLE — NO CHANGE)
                    Container(
                      height: 45,
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2A2A),
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.05),
                        ),
                      ),
                      child: TextField(
                        controller: controller,
                        autofocus: true,
                        style: TextStyle(color: Colors.white, fontSize: 13.sp),
                        cursorColor: const Color(0xFF7B61FF),
                        decoration: const InputDecoration(
                          hintText: "Paste Link...",
                          hintStyle: TextStyle(color: Color(0xFFA4A4A4)),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.fromLTRB(0, 8, 0, 0),
                        ),
                      ),
                    ),

                    SizedBox(height: 20.h),

                    /// 🔥 DONE BUTTON (SAME DESIGN + NEW LOGIC)
                    SizedBox(
                      width: double.infinity,
                      height: 48.h,
                      child: GestureDetector(
                        onTap: () {
                          final link = controller.text.trim();

                          if (link.isNotEmpty) {
                            _links.add(link); // ✅ MULTIPLE SUPPORT
                          }

                          setState(() {});
                          Navigator.pop(context);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Color(0xFF299FF1),
                                Color(0xFFB33BC2),
                                Color(0xFFF9246B),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14.r),
                          ),

                          child: Center(
                            child: Text(
                              "Add",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 6.h),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showTagFriendsBottomSheet(BuildContext context) async {
    final selected = await TagFriendsBottomSheet.show(
      context,
      initialSelectedFriends: _taggedFriends,
    );
    if (selected != null) setState(() => _taggedFriends = selected);
  }

  bool _validateDraft() {
    validation.clearAll();

    bool isValid = true;

    validation.errors.image = AppValidator.requiredImage(
      controller.coverImage.value,
      "Please upload an image",
    );

    if (validation.errors.image != null) {
      isValid = false;
    }

    validation.update();

    return isValid;
  }

  bool _validatePost() {
    validation.clearAll();

    bool isValid = true;

    validation.errors.image = AppValidator.requiredImage(
      controller.coverImage.value,
      "Please upload image",
    );

    validation.errors.title = AppValidator.required(
      controller.localTitleController.text,
      "Please enter title",
    );

    validation.errors.description = AppValidator.required(
      controller.localDescriptionController.text,
      "Please enter description",
    );

    validation.errors.reward = AppValidator.required(
      controller.rewardTitleController.text,
      "Please Add reward",
    );

    validation.errors.rules = AppValidator.required(
      controller.localRulesController.text,
      "Please enter rules",
    );

    validation.errors.duration = AppValidator.required(
      controller.selectedDuration.value,
      "Please select challenge duration",
    );

    if (validation.errors.image != null ||
        validation.errors.title != null ||
        validation.errors.description != null ||
        validation.errors.reward != null ||
        validation.errors.rules != null ||
        validation.errors.duration != null) {
      isValid = false;
    }

    validation.update();

    return isValid;
  }

  Future<void> _postLocalChallenge() async {
    FocusScope.of(context).unfocus();
    if (!_validatePost()) {
      return;
    }

    final request = CreateChallengeRequest(
      challengeType: "Local",
      coverImage: controller.coverImage.value,
      title: controller.localTitleController.value.text.trim(),
      description: controller.localDescriptionController.text.trim(),
      hashtag: controller.localHashtagController.text.trim(),
      rewardTitle: controller.rewardTitleController.text.trim(),
      rewardUsage: controller.rewardUsageController.text.trim(),
      rules: controller.localRulesController.text.trim(),
      duration: controller.selectedDurationApi.value,
      location: _location,
      allowComments: controller.moreOptions.value.allowComments,
      allowReuse: controller.moreOptions.value.allowReuse,
      aiGeneratedContent: controller.moreOptions.value.aiGeneratedContent,
      saveToDevice: controller.moreOptions.value.saveToDevice,
      saveWithWatermark: controller.moreOptions.value.saveWithWatermark,
      privacy: controller.postPrivacy.value.apiValue,
      challengeCategory: "trending",

      taggedBusiness: _selectedBusinessName == null
          ? null
          : TaggedBusinessRequest(name: _selectedBusinessName!),
      isDraft: false,
    );

    final success = await controller.createChallenge(request);

    if (success && mounted) {
      await Future.delayed(const Duration(milliseconds: 400));
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      if (mounted) {
        context.go('${AppRoutes.socialNavigation}?refresh=true&t=$timestamp');
      }
    }
  }

  Future<void> _saveVsDraft() async {
    FocusScope.of(context).unfocus();

    if (!_validateDraft()) {
      return;
    }

    final request = CreateChallengeRequest(
      challengeType: "Local",
      coverImage: controller.coverImage.value,
      title: controller.localTitleController.value.text.trim(),
      description: controller.localDescriptionController.text.trim(),
      hashtag: controller.localHashtagController.text.trim(),
      rewardTitle: controller.rewardTitleController.text.trim(),

      rewardUsage: controller.rewardUsageController.text.trim(),

      rules: controller.localRulesController.text.trim(),
      duration: controller.selectedDurationApi.value,
      location: _location,
      allowComments: controller.moreOptions.value.allowComments,
      allowReuse: controller.moreOptions.value.allowReuse,
      aiGeneratedContent: controller.moreOptions.value.aiGeneratedContent,
      saveToDevice: controller.moreOptions.value.saveToDevice,
      saveWithWatermark: controller.moreOptions.value.saveWithWatermark,
      privacy: controller.postPrivacy.value.apiValue,
      challengeCategory: "trending",

      taggedBusiness: _selectedBusinessName == null
          ? null
          : TaggedBusinessRequest(name: _selectedBusinessName!),
      isDraft: true,
    );

    debugPrint("========== DRAFT ==========");
    debugPrint(request.toJson().toString());

    final success = await controller.createChallenge(request, isDraft: true);

    if (success && mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _selectImage() async {
    final source = await showImageSourceBottomSheet(context);
    if (source == null) return;
    if (source == ChallengeImageSource.camera) {
      controller.pickImage(ImageSource.camera);
    } else {
      controller.pickImage(ImageSource.gallery);
    }
    validation.clearImage();
  }


  void _fillDraftData() {
    if (!widget.isEdit || widget.draft == null) return;

    final details = widget.draft!.challengeDetails;
    if (details == null) return;

    /// ---------------- IMAGE ----------------
    controller.coverImage.value = details.coverImage ?? "";

    /// ---------------- LOCATION ----------------
    _location = details.location;

    /// ---------------- TITLE ----------------
    controller.localTitleController.text =
        details.title ?? "";

    /// ---------------- DESCRIPTION ----------------
    controller.localDescriptionController.text =
        details.description ?? "";

    /// ---------------- HASHTAG ----------------
    controller.localHashtagController.text =
        details.hashtag ?? "";

    /// ---------------- RULES ----------------
    controller.localRulesController.text =
        details.rules ?? "";

    /// ---------------- REWARD ----------------
    controller.rewardTitleController.text =
        details.rewardTitle ?? "";

    controller.rewardUsageController.text =
        details.rewardUsage ?? "";

    controller.hasReward.value =
        (details.rewardTitle?.trim().isNotEmpty == true) ||
            (details.rewardUsage?.trim().isNotEmpty == true);

    /// ---------------- DURATION ----------------
    if (details.duration != null &&
        details.duration!.isNotEmpty) {
      try {
        final item = controller.durationItems.firstWhere(
              (e) => e["value"] == details.duration,
        );

        controller.selectDuration(item);
      } catch (_) {}
    }

    /// ---------------- TAG BUSINESS ----------------
    _selectedBusinessName = details.taggedBusiness?.name;
    _selectedBusinessPlaceId =
        details.taggedBusiness?.businessId;

    _selectedBusiness = details.taggedBusiness?.name;

    /// ---------------- PRIVACY ----------------
    switch ((details.privacy ?? "").toLowerCase()) {
      case "friends":
        controller.postPrivacy.value = PostPrivacy.friends;
        _visibility = "Friends";
        break;

      case "only_me":
      case "onlyme":
        controller.postPrivacy.value = PostPrivacy.onlyMe;
        _visibility = "Only you";
        break;

      default:
        controller.postPrivacy.value = PostPrivacy.everyone;
        _visibility = "Everyone";
    }

    /// ---------------- MORE OPTIONS ----------------
    controller.moreOptions.value = PostMoreOptions(
      allowComments: details.allowComments,
      allowReuse: details.allowReuse,
      aiGeneratedContent: details.aiGeneratedContent,
    );

    if (mounted) {
      setState(() {});
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: Obx(() {
        return Column(
          children: [
            SizedBox(height: MediaQuery.of(context).padding.top + 2.h),
            QuickVoteHeader(
              title: widget.title ?? '',

              onPreview: () {
                final model = ChallengePreviewModel(
                  type: widget.challengeType ?? ChallengeType.quickVote,
                  title: controller.localTitleController.text.trim(),
                  image: controller.coverImage.value,

                  caption: controller.localDescriptionController.text.trim(),

                  hashtag: controller.localHashtagController.text.trim(),

                  location: _location ?? "",

                  duration: controller.selectedDurationApi.value.isEmpty
                      ? 0
                      : int.tryParse(
                              controller.selectedDurationApi.value
                                  .split("_")
                                  .first,
                            ) ??
                            0,

                  question: "",

                  options: const [],

                  mention: _taggedFriends
                      .map((e) => e.fullName ?? "")
                      .join(", "),

                  link: _links.join(", "),
                );

                previewController.setPreview(model);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ChallengePreviewScreen(),
                  ),
                );
              },

              onMusicTap: () {
                // Music
              },
              onClose: () => Navigator.pop(context),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  top: 16.w,
                  left: 16.w,
                  right: 16.w,
                  bottom: 16.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 12.h),
                    UploadImageCard(
                      imageFile: controller.selectedImage.value,
                      imageUrl: controller.coverImage.value,
                      isUploading: controller.isUploadingImage.value,
                      onTap: _selectImage,
                      onRemove: () {
                        controller.selectedImage.value = null;
                        controller.coverImage.value = "";
                        validation.clearImage();
                        setState(() {});
                      },
                    ),
                    GetBuilder<ValidationController>(
                      tag: "local_challenge_validation",
                      builder: (_) {
                        return ValidationText(error: validation.errors.image);
                      },
                    ),
                    SizedBox(height: 15.h),

                    // Form fields matching Figma: Add Location, Title, Caption, Hashtag, Mention, Link, Privacy, More options, Share to
                    _buildCreatePostFormFields(),
                    SizedBox(height: 20.h),

                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 56.h,
                            child: Obx(
                              () => OutlinedButton(
                                onPressed: controller.isDraftLoading.value
                                    ? null
                                    : () => _saveVsDraft(),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: Color(0xFF343434),
                                  ),
                                  backgroundColor: const Color(0xFF151515),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18.r),
                                  ),
                                ),
                                child: controller.isDraftLoading.value
                                    ? SizedBox(
                                        width: 22.w,
                                        height: 22.w,
                                        child: const CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                Colors.white,
                                              ),
                                        ),
                                      )
                                    : Text(
                                        "Save draft",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 17.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(width: 14.w),

                        Expanded(
                          child: SizedBox(
                            height: 56.h,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18.r),
                                gradient: const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0xFF3AA7FF),
                                    Color(0xFFB13EFF),
                                    Color(0xFFFF2E7A),
                                  ],
                                ),
                              ),
                              child: Obx(
                                () => ElevatedButton(
                                  onPressed: controller.isPostLoading.value
                                      ? null
                                      : () => _postLocalChallenge(),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    disabledBackgroundColor: Colors.transparent,
                                    disabledForegroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18.r),
                                    ),
                                  ),
                                  child: controller.isPostLoading.value
                                      ? SizedBox(
                                          width: 22.w,
                                          height: 22.w,
                                          child:
                                              const CircularProgressIndicator(
                                                strokeWidth: 2.2,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                      Color
                                                    >(Colors.white),
                                              ),
                                        )
                                      : Text(
                                          "Post",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 17.sp,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
