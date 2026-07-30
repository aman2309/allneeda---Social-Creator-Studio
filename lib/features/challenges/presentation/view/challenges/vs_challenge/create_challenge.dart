import 'dart:async';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mr_amani_customer_app/core/services/global_audio_controller.dart';
import 'package:mr_amani_customer_app/core/utils/app_dropdown.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/validation/app_validator.dart';
import 'package:mr_amani_customer_app/core/validation/validation_controller.dart';
import 'package:mr_amani_customer_app/core/validation/validation_text.dart';
import 'package:mr_amani_customer_app/features/challenges/models/create_challenge_request.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_preview_controller.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/challenge_preview/challenge_preview_model.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/challenge_preview/preview/challenge_preview_screen.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/quick_vote/widgets/caption_section.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/quick_vote/widgets/image_source_bottomsheet.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/quick_vote/widgets/quick_vote_header.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_location_select_page.dart';
import 'package:mr_amani_customer_app/core/utils/location_address_formatter.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/widgets/create_post_tag_pill.dart';
import 'package:mr_amani_customer_app/core/services/cross_posting_publish_service.dart';
import 'package:mr_amani_customer_app/core/services/cross_posting_tiktok_service.dart';
import 'package:mr_amani_customer_app/core/services/cross_posting_twitter_service.dart';
import 'package:mr_amani_customer_app/core/services/cross_posting_youtube_service.dart';
import 'package:mr_amani_customer_app/core/services/permission_helper.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_song_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/cross_posting_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/post_privacy_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/tag_business_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/tag_friends_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/widgets/more_options_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/widgets/privacy_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/widgets/vs_upload_card.dart';
import 'package:mr_amani_customer_app/features/friend_requests/data/models/friend_model.dart';
import 'package:mr_amani_customer_app/features/reel_draft/data/models/reel_draft_model.dart';



/// Page for creating a post after selecting media (images or videos)
class socialCreateVsChallenge extends StatefulWidget {
  const socialCreateVsChallenge({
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
  State<socialCreateVsChallenge> createState() => _socialCreateVsChallengeState();
}

class _socialCreateVsChallengeState extends State<socialCreateVsChallenge> {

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


  final ChallengeController controller =
  Get.put(ChallengeController());

  final previewController = Get.put(
    ChallengePreviewController(),
    permanent: true,
  );
  final ValidationController validation =
  Get.put(
    ValidationController(),
    tag: "vs_challenge_validation",
  );


  static const String _appCallbackScheme = 'allneeda';

  static const String _instagramClientId = '2449419882176255';
  static const String _instagramRedirectUri =
      'https://api-dev.allneeda.com/instagram-callback';

  static const String _updateProfileUrl =
      'https://api-dev.allneeda.com/api/api/v2/user/updateProfile';

  static String get _connectionsApi => ApiEndpoints.crossPostingConnections;


  Future<void> loadConnectedPlatforms() async {
    try {

      final mongoId = await TokenStorage.getMongoUserId();

      print("CONNECTED PLATFORM USER ID => $mongoId");

      if (mongoId == null || mongoId.isEmpty) {
        print("Mongo user id not found");
        return;
      }

      final dio = Dio();

      final api = "$_connectionsApi/$mongoId";

      print("CONNECTED PLATFORM API => $api");

      final response = await dio.get(api);

      print("CONNECTED PLATFORM STATUS => ${response.statusCode}");
      print("CONNECTED PLATFORMS RESPONSE => ${response.data}");

      final data = response.data;

      final connections = ApiEndpoints.parseCrossPostingConnections(data);

      print("CONNECTIONS => $connections");

      if (connections == null) {
        print("CONNECTIONS LIST NOT FOUND");
        return;
      }

      print("TOTAL CONNECTED PLATFORMS => ${connections.length}");

      /// CLEAR OLD IDS
      selectedPlatformIds.clear();

      for (final item in connections) {
        print("--------------------------------");
        print("CONNECTED ITEM => $item");

        final platform = ApiEndpoints.normalizeCrossPostingPlatformId(
          item["platform"]?.toString(),
        );

        final connectionId = item["_id"]?.toString();

        final userId = item["userId"]?.toString();

        print("FOUND PLATFORM => $platform");
        print("FOUND USER ID => $userId");
        print("FOUND CONNECTION ID => $connectionId");

        if (platform.isEmpty) {
          print("PLATFORM NULL OR EMPTY");
          continue;
        }

        try {
          final existing = _platforms.firstWhere(
                (e) => e.id.toLowerCase().trim() == platform,
          );

          print("MATCHED PLATFORM => ${existing.name}");

          /// MARK CONNECTED
          existing.isConnected = true;

          /// AUTO SELECT
          existing.isSelected = true;

          /// SAVE META
          existing.meta = {"userId": userId, "connectionId": connectionId};

          print(
            "PLATFORM UPDATED => "
                "isConnected=${existing.isConnected}, "
                "isSelected=${existing.isSelected}",
          );

          /// ADD TO SELECTED IDS
          if (!selectedPlatformIds.contains(existing.id)) {
            selectedPlatformIds.add(existing.id);

            print("ADDED TO SELECTED IDS => ${existing.id}");
          }
        } catch (e) {
          print("PLATFORM MATCH ERROR => $e");
        }
      }

      print("========================================");
      print("FINAL SELECTED IDS => $selectedPlatformIds");

      final selectedNames = _platforms
          .where((e) => e.isSelected)
          .map((e) => e.name)
          .toList();

      print("FINAL SELECTED NAMES => $selectedNames");
      print("========================================");

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print("LOAD CONNECTED PLATFORMS ERROR => $e");
    }
  }

  final List<CrossPostPlatform> _platforms = [
    CrossPostPlatform(
      id: 'allneeda',
      name: 'Allneeda',
      icon: 'assets/images/share/allneeda.webp',
      isSelected: true,
      isConnected: true,
    ),
    CrossPostPlatform(
      id: 'facebook',
      name: 'Facebook',
      subtitle: 'Share with your Facebook audience',

      icon: 'assets/images/share/facebook.webp',
      isConnected: false,
      isSelected: false,
    ),
    CrossPostPlatform(
      id: 'instagram',
      name: 'Instagram',
      subtitle: 'Post to your Instagram profile',
      icon: 'assets/images/share/instagram.webp',
      isConnected: false,
      isSelected: false,
    ),
    CrossPostPlatform(
      id: 'tiktok',
      name: 'TikTok',
      subtitle: 'Share your video on TikTok',
      icon: 'assets/images/share/tiktok.webp',
      isConnected: false,
      isSelected: false,
    ),
    CrossPostPlatform(
      id: 'x',
      name: 'X',
      subtitle: 'Share as a post on X',
      icon: 'assets/images/share/x.webp',
      isConnected: false,
      isSelected: false,
    ),
    CrossPostPlatform(
      id: 'youtube',
      name: 'YouTube',
      subtitle: 'Share your video on YouTube',
      icon: 'assets/images/share/y.webp',
      isConnected: false,
      isSelected: false,
    ),
  ];

  List<String> selectedPlatformIds = [];

  List<String> get selectedNames =>
      _platforms.where((e) => e.isSelected).map((e) => e.name).toList();

  /// Platforms sent as `shareTo` on `POST /api/v2/Reel/create` (connected + checked).
  List<String> get _shareToForReelCreate => _platforms
      .where((p) => p.isConnected && p.isSelected)
      .map((p) => p.id)
      .toList();

  Future<void> openCrossPostingSheet() async {
    final result = await showCrossPostingBottomSheet(
      context: context,
      platforms: _platforms,
    );

    if (result != null) {
      setState(() {
        for (final updatedItem in result) {
          final index = _platforms.indexWhere((e) => e.id == updatedItem.id);
          if (index != -1) {
            _platforms[index] = updatedItem;
          }
        }

        selectedPlatformIds = _platforms
            .where((e) => e.isSelected)
            .map((e) => e.id)
            .toList();
      });

      log('Selected IDs: $selectedPlatformIds');
      log('Selected Names: $selectedNames');

      /// Post API me ye bhejna hai:
      /// "shareTo": selectedPlatformIds
    }
  }

  Future<void> _connectPlatform({
    required BuildContext context,
    required CrossPostPlatform item,
    required VoidCallback refreshUi,
  }) async {
    switch (item.id) {
      case 'facebook':

        break;
      case 'instagram':

        break;
      case 'x':
        await connectX(context: context, item: item, refreshUi: refreshUi);
        break;
      case 'tiktok':
        await connectTikTok(
          context: context,
          item: item,
          refreshUi: refreshUi,
        );
        break;
      case 'youtube':
        await connectYouTube(
          context: context,
          item: item,
          refreshUi: refreshUi,
        );
        break;
      default:
        throw Exception('${item.name} connect not supported yet');
    }
  }

  void _applyYoutubeConnectionToItem({
    required CrossPostPlatform item,
    String? userId,
    String? connectionId,
  }) {
    if (userId != null || connectionId != null) {
      item.meta = {
        if (userId != null) 'userId': userId,
        if (connectionId != null) 'connectionId': connectionId,
      };
    }
    item.isConnected = true;
    item.isSelected = true;
    if (!selectedPlatformIds.contains(item.id)) {
      selectedPlatformIds.add(item.id);
    }
  }

  void _syncYoutubeItemFromPlatforms(CrossPostPlatform item) {
    try {
      final synced = _platforms.firstWhere((e) => e.id == 'youtube');
      item.isConnected = synced.isConnected;
      item.isSelected = synced.isSelected;
      item.meta = synced.meta != null ? Map<String, dynamic>.from(synced.meta!) : null;
      if (synced.isSelected && !selectedPlatformIds.contains(item.id)) {
        selectedPlatformIds.add(item.id);
      }
    } catch (_) {}
  }

  Future<void> connectYouTube({
    required BuildContext context,
    required CrossPostPlatform item,
    required VoidCallback refreshUi,
  }) async {
    try {
      item.isConnecting = true;
      refreshUi();

      final mongoId = await TokenStorage.getMongoUserId();
      if (mongoId == null || mongoId.isEmpty) {
        throw Exception('User id not found');
      }

      final youtubeService = CrossPostingYoutubeService();
      final callbackUri = await youtubeService.authenticate();
      final meta = await youtubeService.completeFromCallback(
        callbackUri: callbackUri,
        mongoUserId: mongoId,
      );

      await loadConnectedPlatforms();
      _syncYoutubeItemFromPlatforms(item);

      if (!item.isConnected) {
        _applyYoutubeConnectionToItem(
          item: item,
          userId: meta.userId,
          connectionId: meta.connectionId,
        );
      }

      if (!item.isConnected) {
        throw Exception('YouTube connection was not saved');
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('YouTube connected successfully')),
        );
      }
    } catch (e) {
      print('YOUTUBE CONNECT ERROR => $e');

      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      item.isConnecting = false;
      refreshUi();
    }
  }

  Future<void> connectInstagram({
    required BuildContext context,
    required CrossPostPlatform item,
    required VoidCallback refreshUi,
  }) async {
    try {
      item.isConnecting = true;
      refreshUi();

      final authUrl =
      Uri.parse(
        'https://api.instagram.com/oauth/authorize',
      )
          .replace(
        queryParameters: {
          'client_id': _instagramClientId,
          'redirect_uri': _instagramRedirectUri,
          'response_type': 'code',
          'scope': 'user_profile,user_media',
        },
      )
          .toString();

      print('INSTAGRAM AUTH URL => $authUrl');

      final callbackResult = await FlutterWebAuth2.authenticate(
        url: authUrl,
        callbackUrlScheme: _appCallbackScheme,
      );

      print('INSTAGRAM CALLBACK RESULT => $callbackResult');

      final uri = Uri.parse(callbackResult);

      final code = uri.queryParameters['code'];
      final error = uri.queryParameters['error'];
      final errorReason = uri.queryParameters['error_reason'];
      final errorDescription = uri.queryParameters['error_description'];

      if (error != null && error.isNotEmpty) {
        throw Exception(errorDescription ?? errorReason ?? error);
      }

      if (code == null || code.isEmpty) {
        throw Exception('Instagram authorization code not found');
      }

      print('INSTAGRAM AUTH CODE => $code');

      await _sendInstagramCodeToBackend(code: code);

      _markConnected(item: item);

      _showSnack(context, 'Instagram connected successfully');
    } catch (e) {
      print('Instagram connect error => $e');
      _showSnack(context, e.toString());
    } finally {
      item.isConnecting = false;
      refreshUi();
    }
  }

  Future<void> _sendInstagramCodeToBackend({required String code}) async {
    final dio = Dio();

    final response = await dio.post(
      'https://api-dev.allneeda.com/api/api/v2/crossPosting/verifyInstagramToken',
      data: {'code': code, 'redirectUri': _instagramRedirectUri},
      options: Options(
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer YOUR_LOGIN_TOKEN',
        },
      ),
    );

    print('Instagram Code Sent Response => ${response.data}');

    if (response.data is Map && response.data['success'] == true) {
      return;
    }

    throw Exception(
      (response.data is Map ? response.data['message'] : null) ??
          'Instagram connection failed',
    );
  }

  Future<void> connectFacebook({
    required BuildContext context,
    required CrossPostPlatform item,
    required VoidCallback refreshUi,
  }) async {
    try {
      item.isConnecting = true;
      refreshUi();

      await FacebookAuth.instance.logOut();

      final result = await FacebookAuth.instance.login(
        permissions: const ['email', 'public_profile'],
        loginBehavior: LoginBehavior.nativeWithFallback,
      );

      if (result.status != LoginStatus.success || result.accessToken == null) {
        throw Exception(result.message ?? 'Facebook login failed');
      }

      final accessToken = result.accessToken!.tokenString;
      print('FACEBOOK ACCESS TOKEN => $accessToken');

      await _sendFacebookTokenToBackend(accessToken: accessToken);

      _markConnected(item: item);

      _showSnack(context, 'Facebook connected successfully');
    } catch (e) {
      print('Facebook connect error => $e');
      _showSnack(context, e.toString());
    } finally {
      item.isConnecting = false;
      refreshUi();
    }
  }

  Future<void> _sendFacebookTokenToBackend({
    required String accessToken,
  }) async {
    final dio = Dio();

    final response = await dio.put(
      _updateProfileUrl,
      data: {'facebookAccessToken': accessToken},
      options: Options(
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer YOUR_LOGIN_TOKEN',
        },
      ),
    );

    print('Facebook Token Sent Response => ${response.data}');

    if (response.data is Map && response.data['success'] == true) {
      return;
    }

    throw Exception(
      (response.data is Map ? response.data['message'] : null) ??
          'Facebook token save failed',
    );
  }

  void _applyTiktokConnectionToItem({
    required CrossPostPlatform item,
    String? userId,
    String? connectionId,
  }) {
    if (userId != null || connectionId != null) {
      item.meta = {
        if (userId != null) 'userId': userId,
        if (connectionId != null) 'connectionId': connectionId,
      };
    }
    item.isConnected = true;
    item.isSelected = true;
    if (!selectedPlatformIds.contains(item.id)) {
      selectedPlatformIds.add(item.id);
    }
  }

  void _syncTiktokItemFromPlatforms(CrossPostPlatform item) {
    try {
      final synced = _platforms.firstWhere((e) => e.id == 'tiktok');
      item.isConnected = synced.isConnected;
      item.isSelected = synced.isSelected;
      item.meta = synced.meta != null ? Map<String, dynamic>.from(synced.meta!) : null;
      if (synced.isSelected && !selectedPlatformIds.contains(item.id)) {
        selectedPlatformIds.add(item.id);
      }
    } catch (_) {}
  }

  Future<void> connectTikTok({
    required BuildContext context,
    required CrossPostPlatform item,
    required VoidCallback refreshUi,
  }) async {
    try {
      item.isConnecting = true;
      refreshUi();

      final mongoId = await TokenStorage.getMongoUserId();
      if (mongoId == null || mongoId.isEmpty) {
        throw Exception('User id not found');
      }

      final tiktokService = CrossPostingTiktokService();
      final callbackUri = await tiktokService.authenticate();
      final meta = await tiktokService.completeFromCallback(
        callbackUri: callbackUri,
        mongoUserId: mongoId,
      );

      await loadConnectedPlatforms();
      _syncTiktokItemFromPlatforms(item);

      if (!item.isConnected) {
        _applyTiktokConnectionToItem(
          item: item,
          userId: meta.userId,
          connectionId: meta.connectionId,
        );
      }

      if (!item.isConnected) {
        throw Exception('TikTok connection was not saved');
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('TikTok connected successfully')),
        );
      }
    } catch (e) {
      print('TIKTOK CONNECT ERROR => $e');

      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      item.isConnecting = false;
      refreshUi();
    }
  }

  void _markConnected({required CrossPostPlatform item}) {
    item.isConnected = true;
    item.isSelected = true;

    if (!selectedPlatformIds.contains(item.id)) {
      selectedPlatformIds.add(item.id);
    }
  }

  void _showSnack(BuildContext context, String text) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _applyXConnectionToItem({
    required CrossPostPlatform item,
    String? userId,
    String? connectionId,
  }) {
    if (userId != null || connectionId != null) {
      item.meta = {
        if (userId != null) 'userId': userId,
        if (connectionId != null) 'connectionId': connectionId,
      };
    }
    item.isConnected = true;
    item.isSelected = true;
    if (!selectedPlatformIds.contains(item.id)) {
      selectedPlatformIds.add(item.id);
    }
  }

  void _syncXItemFromPlatforms(CrossPostPlatform item) {
    try {
      final synced = _platforms.firstWhere((e) => e.id == 'x');
      item.isConnected = synced.isConnected;
      item.isSelected = synced.isSelected;
      item.meta = synced.meta != null ? Map<String, dynamic>.from(synced.meta!) : null;
      if (synced.isSelected && !selectedPlatformIds.contains(item.id)) {
        selectedPlatformIds.add(item.id);
      }
    } catch (_) {}
  }

  Future<void> connectX({
    required BuildContext context,
    required CrossPostPlatform item,
    required VoidCallback refreshUi,
  }) async {
    try {
      item.isConnecting = true;
      refreshUi();

      final mongoId = await TokenStorage.getMongoUserId();
      if (mongoId == null || mongoId.isEmpty) {
        throw Exception('User id not found');
      }

      final twitterService = CrossPostingTwitterService();
      final callbackUri = await twitterService.authenticate();
      final meta = await twitterService.completeFromCallback(
        callbackUri: callbackUri,
        mongoUserId: mongoId,
      );

      await loadConnectedPlatforms();
      _syncXItemFromPlatforms(item);

      if (!item.isConnected) {
        _applyXConnectionToItem(
          item: item,
          userId: meta.userId,
          connectionId: meta.connectionId,
        );
      }

      if (!item.isConnected) {
        throw Exception('X connection was not saved');
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('X connected successfully')),
        );
      }
    } catch (e) {
      print('X CONNECT ERROR => $e');

      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      item.isConnecting = false;
      refreshUi();
    }
  }

  Future<List<CrossPostPlatform>?> showCrossPostingBottomSheet({
    required BuildContext context,
    required List<CrossPostPlatform> platforms,
  }) async {
    final localPlatforms = platforms.map((e) => e.copy()).toList();

    return await showModalBottomSheet<List<CrossPostPlatform>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final selectablePlatforms = localPlatforms.where((e) {
              return e.isConnected;
            }).toList();

            final bool allSelected =
                selectablePlatforms.isNotEmpty &&
                    selectablePlatforms.every((e) => e.isSelected);

            void toggleSelectAll() {
              final newValue = !allSelected;
              for (final item in selectablePlatforms) {
                item.isSelected = newValue;
              }
              setModalState(() {});
            }

            return SafeArea(
              top: false,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0A0A),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24.r),
                    topRight: Radius.circular(24.r),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.only(bottom: 18.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(height: 12.h),

                      /// Header
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18.w),
                        child: Row(
                          children: [
                            Text(
                              'Cross-posting',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: toggleSelectAll,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 9.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2B2B2B),
                                  borderRadius: BorderRadius.circular(22.r),
                                ),
                                child: Text(
                                  allSelected ? 'Unselect All' : 'Select All',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 14.w),
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 26.sp,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 18.h),

                      Divider(
                        color: Colors.white.withOpacity(0.16),
                        thickness: 1,
                        height: 1,
                      ),

                      SizedBox(height: 10.h),

                      /// Platform list
                      Flexible(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              ...localPlatforms.map(
                                    (item) => CrossPostTile(
                                  platform: item,
                                  onTap: () {

                                    final canToggle = item.isConnected;

                                    if (!canToggle) return;

                                    item.isSelected = !item.isSelected;
                                    setModalState(() {});
                                  },

                                  onConnect: !item.isConnected
                                      ? () async {
                                    await _connectPlatform(
                                      context: context,
                                      item: item,
                                      refreshUi: () =>
                                          setModalState(() {}),
                                    );
                                  }
                                      : null,
                                ),
                              ),

                              SizedBox(height: 20.h),

                              /// Done button
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10.w),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF51A2FF), // blue
                                          Color(0xFFAD46FF), // purple
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.pop(context, localPlatforms);
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            14.r,
                                          ),
                                        ),
                                        padding: EdgeInsets.symmetric(
                                          vertical: 14
                                              .h, // ✅ SAME AS BEFORE (height fix)
                                        ),
                                      ),
                                      child: Text(
                                        'Done',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: 8.h),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }


  /// Selected external platforms with a valid OAuth connection.
  List<Map<String, String>> _buildCrossPostTargets() {
    final targets = <Map<String, String>>[];
    for (final platform in _platforms) {
      if (!platform.isSelected || !platform.isConnected) continue;
      final connectionId = platform.meta?['connectionId']?.toString();
      if (connectionId == null || connectionId.isEmpty) continue;
      targets.add({
        'platform': platform.id,
        'connectionId': connectionId,
      });
    }
    return targets;
  }

  List<Map<String, String>> _snapshotCrossPostTargets() {
    return _buildCrossPostTargets()
        .map((e) => Map<String, String>.from(e))
        .toList();
  }

  /// Skips platforms already published via Reel `shareTo` (e.g. tiktok, youtube).
  List<Map<String, String>> _manualCrossPostTargets(List<String>? shareTo) {
    final autoShare = shareTo?.map((e) => e.toLowerCase()).toSet() ?? {};
    return _snapshotCrossPostTargets().where((target) {
      final platform = (target['platform'] ?? '').toLowerCase();
      if (platform == 'tiktok' && autoShare.contains('tiktok')) {
        return false;
      }
      if (platform == 'youtube' && autoShare.contains('youtube')) {
        return false;
      }
      return true;
    }).toList();
  }

  /// Safe cross-post publish (no [BuildContext] — for use after navigation).
  Future<void> _publishCrossPostInBackground({
    required List<Map<String, String>> targets,
    required String caption,
    required String title,
    required List<SelectedVideo> videosForUpload,
  }) async {
    if (targets.isEmpty) return;

    final mongoId = await TokenStorage.getMongoUserId();
    if (mongoId == null || mongoId.isEmpty) {
      debugPrint('Cross-post publish: mongo user id missing');
      return;
    }

    final videoPath = videosForUpload.isNotEmpty
        ? videosForUpload.first.path
        : '';

    await CrossPostingPublishService().publish(
      mongoUserId: mongoId,
      targets: targets,
      caption: caption,
      title: title,
      videoLocalOrRemotePath: videoPath.isEmpty ? null : videoPath,
    );
  }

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

    debugPrint("========== BUSINESS SELECT ==========");
    debugPrint("Selected Name      : ${tag?.name}");
    debugPrint("Google Place Id    : ${tag?.googlePlaceId}");
    debugPrint("Display Label      : ${result.displayLabel}");
    debugPrint("=====================================");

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
    loadConnectedPlatforms();


    if (widget.isEdit && widget.draft != null) {
      _fillDraftData();
    }




    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _clearLocationIfPermissionDenied();
    });

    Future.microtask(() async {
      await GlobalAudioController.stopAll();
    });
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

                controller.vsHashtagController.text =
                "${controller.vsHashtagController.text.trim()} #";

                controller.vsHashtagController.selection = TextSelection.collapsed(
                  offset: controller.vsHashtagController.text.length,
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
              label: _links.isEmpty
                  ? 'Link'
                  : '${_links.length} links',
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
              padding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 14.h,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(
                  color: const Color(0xFF303030),
                  width: 1,
                ),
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
              ).toList(),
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
                  border: Border.all(
                    color: const Color(0xFF303030),
                    width: 1,
                  ),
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

        GetBuilder<ValidationController>(
          tag: "vs_challenge_validation",
          builder: (_) {
            return CaptionSection(
              captionController:
              controller.vsCaptionController,
              hashtagController:
              controller.vsHashtagController,
              captionError:
              validation.errors.caption,

              onCaptionChanged:
              validation.clearCaption,

              onHashtagChanged: () {},

            );
          },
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
                text: "*",
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 18.sp,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        Obx(
              () {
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
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                  ),
                );
              },

              onChanged: (item) {
                controller.selectDuration(item);
                validation.clearDuration();
              },
            );
          },
        ),
        GetBuilder<ValidationController>(
          tag: "vs_challenge_validation",
          builder: (_) {
            return ValidationText(
              error: validation.errors.duration,
            );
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
                      fontSize: 14.sp,fontWeight: FontWeight.bold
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
                      fontSize: 14.sp,fontWeight: FontWeight.bold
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
                    fontSize: 14.sp,fontWeight: FontWeight.bold
                  ),
                ),
                const Spacer(),
                Icon(Icons.chevron_right, color: Colors.white54, size: 24.w),
              ],
            ),
          ),
        ),
        SizedBox(height: 12.h),

        ///New Cross Posting
        GestureDetector(
          onTap: openCrossPostingSheet,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            child: Row(
              children: [
                Text(
                  'Cross-posting',
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 15.sp,fontWeight: FontWeight.bold
                  ),
                ),
                const Spacer(),
                Icon(Icons.chevron_right, color: Colors.white54, size: 24.w),
              ],
            ),
          ),
        ),
        SizedBox(height: 8.h),

        if (selectedNames.isNotEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.08),
                  Colors.white.withOpacity(0.03),
                ],
              ),
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// HEADER
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(7.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7B61FF).withOpacity(0.18),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(
                        Icons.share,
                        color: Colors.white,
                        size: 16.w,
                      ),
                    ),

                    SizedBox(width: 10.w),

                    Text(
                      "Selected Platforms",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const Spacer(),

                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7B61FF).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      child: Text(
                        "${selectedNames.length} Selected",
                        style: TextStyle(
                          color: const Color(0xFFB79CFF),
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 14.h),

                /// SELECTED SOCIALS
                Wrap(
                  spacing: 10.w,
                  runSpacing: 10.h,
                  children: _platforms
                      .where((e) => e.isSelected)
                      .map(
                        (e) => Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(40.r),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.08),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          /// SOCIAL ICON
                          Container(
                            width: 26.w,
                            height: 26.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.05),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(100.r),
                              child: Image.asset(e.icon, fit: BoxFit.cover),
                            ),
                          ),

                          SizedBox(width: 8.w),

                          /// SOCIAL NAME
                          Text(
                            e.name,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          SizedBox(width: 6.w),

                          /// CHECK ICON
                          Icon(
                            Icons.check_circle,
                            color: const Color(0xFF7B61FF),
                            size: 16.w,
                          ),
                        ],
                      ),
                    ),
                  )
                      .toList(),
                ),
              ],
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
          border: Border.all(
            color: const Color(0xFF303030),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 14.sp,
            ),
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

  bool _validateVsDraft() {
    validation.clearAll();

    bool isValid = true;

    validation.errors.image1 = AppValidator.requiredImage(
      controller.vsImage1Url.value,
      "Please upload first image",
    );

    validation.errors.image2 = AppValidator.requiredImage(
      controller.vsImage2Url.value,
      "Please upload second image",
    );

    if (validation.errors.image1 != null ||
        validation.errors.image2 != null) {
      isValid = false;
    }

    validation.update();

    return isValid;
  }
  bool _validateVsPost() {
    validation.clearAll();

    bool isValid = true;

    validation.errors.image1 = AppValidator.requiredImage(
      controller.vsImage1Url.value,
      "Please upload first image",
    );

    validation.errors.image2 = AppValidator.requiredImage(
      controller.vsImage2Url.value,
      "Please upload second image",
    );

    validation.errors.title1 = AppValidator.required(
      controller.vsTitle1Controller.text,
      "Please enter first title",
    );

    validation.errors.title2 = AppValidator.required(
      controller.vsTitle2Controller.text,
      "Please enter second title",
    );

    validation.errors.caption = AppValidator.required(
      controller.vsCaptionController.text,
      "Please enter caption",
    );
    validation.errors.duration = AppValidator.required(
      controller.selectedDuration.value,
      "Please select challenge duration",
    );

    if (validation.errors.image1 != null ||
        validation.errors.image2 != null ||
        validation.errors.title1 != null ||
        validation.errors.title2 != null ||
        validation.errors.caption != null ||
        validation.errors.duration != null) {
      isValid = false;
    }

    validation.update();

    return isValid;
  }

  Future<void> _submitVsChallenge() async {

    FocusScope.of(context).unfocus();
    if (!_validateVsPost()) {
      return;
    }

    final request = CreateChallengeRequest(

      challengeType: "VSChallenge",

      vsItem1: VsItemRequest(
        image: controller.vsImage1Url.value,
        title: controller.vsTitle1Controller.text.trim(),
      ),

      vsItem2: VsItemRequest(
        image: controller.vsImage2Url.value,
        title: controller.vsTitle2Controller.text.trim(),
      ),
      caption: controller.vsCaptionController.text.trim(),
      hashtag: controller.vsHashtagController.text.trim(),
      duration: controller.selectedDurationApi.value,
      location: _location,

      allowComments: controller.moreOptions.value.allowComments,

      allowReuse: controller.moreOptions.value.allowReuse,

      aiGeneratedContent:
      controller.moreOptions.value.aiGeneratedContent,

      saveToDevice:
      controller.moreOptions.value.saveToDevice,

      saveWithWatermark:
      controller.moreOptions.value.saveWithWatermark,

      privacy:
      controller.postPrivacy.value.apiValue,
      crossPost: false,
      challengeCategory: "trending",

      taggedBusiness: _selectedBusinessName == null
          ? null
          : TaggedBusinessRequest(
        name: _selectedBusinessName!,

      ),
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
    if (!_validateVsDraft()) {
      return;
    }

    final request = CreateChallengeRequest(

      challengeType: "VSChallenge",

      vsItem1: VsItemRequest(
        image: controller.vsImage1Url.value,
        title: controller.vsTitle1Controller.text.trim(),
      ),

      vsItem2: VsItemRequest(
        image: controller.vsImage2Url.value,
        title: controller.vsTitle2Controller.text.trim(),
      ),
      caption: controller.vsCaptionController.text.trim(),
      hashtag: controller.vsHashtagController.text.trim(),
      duration: controller.selectedDurationApi.value,
      location: _location,

      allowComments: controller.moreOptions.value.allowComments,

      allowReuse: controller.moreOptions.value.allowReuse,

      aiGeneratedContent:
      controller.moreOptions.value.aiGeneratedContent,

      saveToDevice:
      controller.moreOptions.value.saveToDevice,

      saveWithWatermark:
      controller.moreOptions.value.saveWithWatermark,

      privacy:
      controller.postPrivacy.value.apiValue,
      crossPost: false,
      challengeCategory: "trending",

      taggedBusiness: _selectedBusinessName == null
          ? null
          : TaggedBusinessRequest(
        name: _selectedBusinessName!,
      ),
      isDraft: true,

    );

    debugPrint("========== VS DRAFT ==========");
    debugPrint(request.toJson().toString());

    final success = await controller.createChallenge(
      request,
      isDraft: true,
    );

    if (success && mounted) {
      Navigator.pop(context);
    }
  }


  String? draftVsImage1;
  String? draftVsImage2;

  void _fillDraftData() {
    final draft = widget.draft;

    if (draft == null) return;

    final details = draft.challengeDetails;

    if (details == null) return;

    /// Images
    draftVsImage1 = details.vsItem1?.image;
    draftVsImage2 = details.vsItem2?.image;

    controller.vsImage1Url.value = details.vsItem1?.image ?? "";
    controller.vsImage2Url.value = details.vsItem2?.image ?? "";

    /// Titles
    controller.vsTitle1Controller.text =
        details.vsItem1?.title ?? "";

    controller.vsTitle2Controller.text =
        details.vsItem2?.title ?? "";

    /// Caption
    controller.vsCaptionController.text =
        details.caption ?? "";

    /// Hashtag
    controller.vsHashtagController.text =
        details.hashtag ?? "";

    /// Duration
    if (details.duration != null &&
        details.duration!.isNotEmpty) {
      try {
        final item = controller.durationItems.firstWhere(
              (e) => e["value"] == details.duration,
        );

        controller.selectDuration(item);
      } catch (_) {}
    }
    /// Privacy
    switch (details.privacy) {
      case "everyone":
        controller.postPrivacy.value = PostPrivacy.everyone;
        _visibility = "Everyone";
        break;

      case "friends":
        controller.postPrivacy.value = PostPrivacy.friends;
        _visibility = "Friends";
        break;

      case "only_you":
        controller.postPrivacy.value = PostPrivacy.onlyMe;
        _visibility = "Only you";
        break;

      default:
        controller.postPrivacy.value = PostPrivacy.everyone;
        _visibility = "Everyone";
    }
    controller.moreOptions.value = PostMoreOptions(
      allowComments: details.allowComments,
      allowReuse: details.allowReuse,
      aiGeneratedContent: details.aiGeneratedContent,
    );

    /// Business
    _selectedBusiness =
        details.taggedBusiness?.name;

    _selectedBusinessName =
        details.taggedBusiness?.name;

    _selectedBusinessPlaceId =
        details.taggedBusiness?.businessId;

    /// Location
    _location = details.location;
    _hashtags.clear();

    if ((details.hashtag ?? "").isNotEmpty) {
      _hashtags = details.hashtag!
          .split(RegExp(r"\s+"))
          .where((e) => e.startsWith("#"))
          .toList();
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top + 2.h,),
          QuickVoteHeader(
            title: widget.title ??'',

            onPreview: () {

              final model = ChallengePreviewModel(
                type: widget.challengeType,

                /// VS Images
                image1: controller.vsImage1Url.value,
                image2: controller.vsImage2Url.value,

                /// VS Titles
                title1: controller.vsTitle1Controller.text.trim(),
                title2: controller.vsTitle2Controller.text.trim(),

                /// Common
                caption: controller.vsCaptionController.text.trim(),
                hashtag: controller.vsHashtagController.text.trim(),

                location: _location ?? "",

                duration: controller.selectedDurationApi.value.isEmpty
                    ? 0
                    : int.tryParse(
                  controller.selectedDurationApi.value.split("_").first,
                ) ??
                    0,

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
                  GetBuilder<ValidationController>(
                    tag: "vs_challenge_validation",
                    builder: (_) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          VsUploadCard(
                            image:  controller.vsImage1.value,
                            imageUrl: draftVsImage1,

                            isUploading: controller.isUploadingVsImage1.value,
                            title: "Upload image 1",
                            onTap: () async {
                              final source =
                              await showImageSourceBottomSheet(context);

                              if (source == null) return;
                              await controller.pickVsImage(
                                1,
                                source == ChallengeImageSource.camera
                                    ? ImageSource.camera
                                    : ImageSource.gallery,
                              );

                              validation.clearImage1();
                            },

                            onRemove: () {

                              controller.removeVsImage(1);

                              validation.clearImage1();

                              draftVsImage1 = null;

                              setState(() {});

                            },
                          ),
                          ValidationText(
                            error: validation.errors.image1,
                          ),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: 15.h),

                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "Title",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        TextSpan(
                          text: " *",
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 16.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8.h),
                  TextField(
                    controller: controller.vsTitle1Controller,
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
                      validation.clearTitle1();
                    },
                    style: const TextStyle(
                      color: Colors.white,
                    ),

                    decoration: InputDecoration(
                      hintText: "Enter 1st image title",
                      hintStyle: const TextStyle(
                        color: Color(0xff808080),
                      ),

                      filled: true,

                      fillColor: const Color(0xff181818),

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: const BorderSide(
                          color: Color(0xff2A2A2A),
                        ),
                      ),

                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: const BorderSide(
                          color: Color(0xff2A2A2A),
                        ),
                      ),

                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: const BorderSide(
                          color: Colors.white24,
                        ),
                      ),
                    ),
                  ),
                  GetBuilder<ValidationController>(
                    tag: "vs_challenge_validation",
                    builder: (_) {
                      return ValidationText(
                        error: validation.errors.title1,
                      );
                    },
                  ),
                  SizedBox(height: 15.h),


                  GetBuilder<ValidationController>(
                    tag: "vs_challenge_validation",
                    builder: (_) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          VsUploadCard(
                            image: controller.vsImage2.value,
                            imageUrl: draftVsImage2,
                            isUploading: controller.isUploadingVsImage2.value,
                            title: "Upload image 2",
                            onTap: () async {

                              final source =
                              await showImageSourceBottomSheet(context);

                              if (source == null) return;

                              await controller.pickVsImage(
                                2,
                                source == ChallengeImageSource.camera
                                    ? ImageSource.camera
                                    : ImageSource.gallery,
                              );

                              validation.clearImage2();
                            },

                            onRemove: () {

                              controller.removeVsImage(2);

                              validation.clearImage2();
                              draftVsImage2 = null;
                              setState(() {});

                            },
                          ),

                          ValidationText(
                            error: validation.errors.image2,
                          ),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: 12.h),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "Title",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        TextSpan(
                          text: " *",
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 16.sp,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 8.h),

                  TextField(
                    controller: controller.vsTitle2Controller,
                    maxLines: null,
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
                      validation.clearTitle2();
                    },

                    style: const TextStyle(
                      color: Colors.white,
                    ),

                    decoration: InputDecoration(
                      hintText:
                      "Enter 2nd image title",
                      hintStyle: const TextStyle(
                        color: Color(0xff808080),
                      ),

                      filled: true,

                      fillColor: const Color(0xff181818),

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: const BorderSide(
                          color: Color(0xff2A2A2A),
                        ),
                      ),

                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: const BorderSide(
                          color: Color(0xff2A2A2A),
                        ),
                      ),

                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: const BorderSide(
                          color: Colors.white24,
                        ),
                      ),
                    ),
                  ),
                  GetBuilder<ValidationController>(
                    tag: "vs_challenge_validation",
                    builder: (_) {
                      return ValidationText(
                        error: validation.errors.title2,
                      );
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
                                  AlwaysStoppedAnimation<Color>(Colors.white),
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
                                    : () => _submitVsChallenge(),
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
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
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
      ),
    );
  }
}
