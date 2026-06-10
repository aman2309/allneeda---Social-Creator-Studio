import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/managers/social_camera_manager.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/providers/social_create_provider.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_audio_text_overlay_preview_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_camera_text_editor_page.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_location_select_page.dart';
import 'package:mr_amani_customer_app/core/utils/location_address_formatter.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/models/social_create_models.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/create_post_service.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/widgets/create_post_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/widgets/create_post_media_section.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/widgets/create_post_audio_preview.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/widgets/create_post_music_player_bar.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_text_post_style_select_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/widgets/create_post_tag_pill.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_preview_layer.dart';
import 'package:mr_amani_customer_app/core/services/cross_posting_publish_service.dart';
import 'package:mr_amani_customer_app/core/services/cross_posting_tiktok_service.dart';
import 'package:mr_amani_customer_app/core/services/cross_posting_twitter_service.dart';
import 'package:mr_amani_customer_app/core/services/cross_posting_youtube_service.dart';
import 'package:mr_amani_customer_app/core/services/permission_helper.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/audio_post_cover_generator.dart';
import 'package:mr_amani_customer_app/core/utils/post_upload_media_store.dart';
import 'package:mr_amani_customer_app/core/services/deepar_service.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_song_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/cross_posting_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/effects_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/post_more_options_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/post_privacy_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/tag_business_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/business_tag/data/local/business_tag_master_data.dart';
import 'package:mr_amani_customer_app/features/business_tag/domain/entities/business_tag.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/tag_friends_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mr_amani_customer_app/features/friend_requests/data/models/friend_model.dart';
import 'package:mr_amani_customer_app/features/reel_draft/domain/usecases/delete_reel_draft.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/reel_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/utils/create_reel_text_helper.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/create_reel_request_model.dart'
    as reel;
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/optimistic_reel_data.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:provider/provider.dart';

import '../../../../services/global_audio_controller.dart'
    show GlobalAudioController;

/// Page for creating a post after selecting media (images or videos)
class SocialCreatePostPage extends StatefulWidget {
  const SocialCreatePostPage({
    super.key,
    this.selectedImages = const <SelectedImage>[],
    this.selectedVideos = const <SelectedVideo>[],
    this.initialEffect,
    this.postToEdit,
    this.reelDraftPostId,
    this.postMode = SocialPostMode.normal,
    this.voteState,
    this.initialCaption,
    this.initialHashtag,
    this.emotionTag,
    this.emotionVisibility,
    this.initialSong,
    this.audioPath,
    this.audioBg,
    this.initialLocation,
    this.isTextPost = false,
    this.textPostContent,
    this.textPostTemplateIndex = 0,
    this.textPostBgColor,
    this.initialTextOverlays = const <SocialTextOverlayItem>[],
    this.initialTextOverlaysPerIndex,
  });

  final List<SelectedImage> selectedImages;
  final List<SelectedVideo> selectedVideos;
  final EffectItem? initialEffect;
  final ReelModel? postToEdit;
  final int? reelDraftPostId;
  final SocialPostMode postMode;
  final VoteState? voteState;
  final String? initialCaption;
  final String? initialHashtag;

  /// From emotion flow: emotion tag (happy/sad/neutral/mixed)
  final String? emotionTag;

  /// From emotion flow: visibility (public/followers/close_friends/private)
  final String? emotionVisibility;

  /// Optional pre-selected song coming from the camera flow or other pages.
  /// When provided (and the post is not a pure video post), this song will be
  /// used as the initial selected music on the create-post screen.
  final Song? initialSong;

  /// For audio posts: path to the raw audio file (uploaded to get audioUrl).
  final String? audioPath;

  /// For audio posts: background color as hex (e.g. #ff8383).
  final String? audioBg;

  /// Pre-selected location from AR/effect flow.
  final String? initialLocation;

  /// True when this is a text-only post (from Text mode).
  final bool isTextPost;

  /// JSON string for text post content (array of text items with styles).
  final String? textPostContent;

  /// Style template index from [SocialTextPostStyleSelectPage] (for cover regen).
  final int textPostTemplateIndex;

  /// Optional custom background color from compose screen.
  final int? textPostBgColor;

  /// Text overlays passed from capture screen for preview continuity.
  final List<SocialTextOverlayItem> initialTextOverlays;

  /// Per combined media index (videos first, then images).
  final Map<int, SocialTextOverlayItem>? initialTextOverlaysPerIndex;

  @override
  State<SocialCreatePostPage> createState() => _SocialCreatePostPageState();
}

class _SocialCreatePostPageState extends State<SocialCreatePostPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _hashtagController = TextEditingController();
  final TextEditingController _linkController = TextEditingController();

  /// Location from Add Location flow (address for display)
  String? _location;

  /// Location coordinates for backend GeoJSON
  double? _locationLat;
  double? _locationLng;

  /// Visibility: "Everyone can view this post", "Followers only", etc.
  String _visibility = 'Everyone can view this post';

  PostVisibility _postVisibility = PostVisibility.everyone;
  PostMoreOptions _moreOptions = const PostMoreOptions();

  Song? _selectedSong;
  List<Friend> _taggedFriends = [];
  List<SelectedImage> _images = [];
  List<SelectedVideo> _videos = [];
  List<SocialTextOverlayItem> _textOverlays = [];
  final Map<int, SocialTextOverlayItem> _overlayPerMediaIndex = {};
  String? _textPostContent;
  int _textPostTemplateIndex = 0;
  int? _textPostBgColor;
  EffectItem? _selectedEffect;
  int _selectedMediaIndex = 0;
  VideoPlayerController? _previewVideoController;
  String? _previewVideoPath;
  final ValueNotifier<bool> _isPostingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _isSavingDraftNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _isDownloadingMedia = ValueNotifier<bool>(false);
  final Dio _dio = Dio();

  // Vote controllers
  late final TextEditingController _voteQuestionController;
  final List<TextEditingController> _voteOptionControllers = [
    TextEditingController(text: 'Yes'),
    TextEditingController(text: 'No'),
    TextEditingController(text: 'others'),
  ];

  String? _titleError;
  String? _captionError;
  String? _selectedBusiness;
  int? _selectedBusinessTagId;
  String? _selectedBusinessName;
  bool _selectedBusinessTagIsStatic = false;

  bool _isTermsAccepted = false;

  List<String> _hashtags = [];
  List<String> _links = [];

  OverlayEntry? _hashtagOverlay;
  final LayerLink _layerLink = LayerLink();

  late final SocialCreateProvider _provider;
  late final SocialCameraManager _cameraManager;

  List<String> _hashtagSuggestions = [
    "trending",
    "love",
    "allneeda",
    "viral",
    "flutter",
    "coding",
    "reels",
    "2026"
        "developer",
  ];
  Widget _buildTermsCheckbox() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _isTermsAccepted = !_isTermsAccepted;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 22.w,
            height: 22.w,
            decoration: BoxDecoration(
              color: _isTermsAccepted
                  ? const Color(0xFF7B61FF)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(6.r),
              border: Border.all(
                color: _isTermsAccepted
                    ? const Color(0xFF7B61FF)
                    : Colors.white54,
                width: 1.5,
              ),
            ),
            child: _isTermsAccepted
                ? Icon(Icons.check, color: Colors.white, size: 16.w)
                : null,
          ),
        ),
        SizedBox(width: 10.w),

        /// TEXT
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(color: Colors.white70, fontSize: 12.sp),
              children: const [
                TextSpan(text: "I agree to the "),
                TextSpan(
                  text: "Terms & Conditions",
                  style: TextStyle(
                    // color: Color(0xFF7B61FF),
                    color: Colors.white70,

                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(text: " and confirm this content follows guidelines."),
              ],
            ),
          ),
        ),
      ],
    );
  }

  ///Social cross posting new
  List<CrossPostPlatform> _crossPostPlatforms = [];

  static const String _appCallbackScheme = 'allneeda';

  // static const String _instagramClientId = '919512547716019';
  static const String _instagramClientId = '2449419882176255';
  static const String _instagramRedirectUri =
      'https://flyweistechnologies.com/instagram-callback';

  static const String _updateProfileUrl =
      'https://flyweistechnologies.com/api/api/v2/user/updateProfile';

  static const String _instagramCallbackScheme = 'allneeda';

  static const String _baseUrl = "https://flyweistechnologies.com/api";

  /// Common callback scheme for app

  /// X
  static const String _xClientId = 'M3VOVnJCakRKemR1QlhmLUV2LUE6MTpjaQ';
  static const String _xRedirectUri = 'allneeda://x-callback';

  /// TikTok
  static const String _tiktokClientKey = 'aw66j558tq3ro1gr';
  static const String _tiktokRedirectUri =
      'https://flyweistechnologies.com/tiktok-callback';

  /// Snapchat
  static const String _snapchatClientId =
      'cf218e05-f087-478f-b577-21d46618e6cf';
  static const String _snapchatRedirectUri = 'allneeda://snapchat-callback';

  static const String _connectionsApi = ApiEndpoints.crossPostingConnections;

  // Future<void> loadConnectedPlatforms() async {
  //   try {
  //     final mongoId = await TokenStorage.getMongoUserId();
  //
  //     print("CONNECTED PLATFORM USER ID => $mongoId");
  //
  //     if (mongoId == null || mongoId.isEmpty) {
  //       print("Mongo user id not found");
  //       return;
  //     }
  //
  //     final dio = Dio();
  //
  //     final response = await dio.get(
  //       "$_connectionsApi/$mongoId",
  //     );
  //
  //     print("CONNECTED PLATFORMS RESPONSE => ${response.data}");
  //
  //     final data = response.data;
  //
  //     if (data is! List) return;
  //
  //     for (final item in data) {
  //       final platform = item["platform"]?.toString().toLowerCase();
  //       final connectionId = item["_id"];
  //       final userId = item["userId"];
  //
  //       print("FOUND CONNECTED => $platform");
  //
  //       final existing = _platforms.where(
  //             (e) => e.id.toLowerCase() == platform,
  //       );
  //
  //       if (existing.isNotEmpty) {
  //         final p = existing.first;
  //
  //         p.isConnected = true;
  //         p.isSelected = true;
  //
  //         p.meta = {
  //           "userId": userId,
  //           "connectionId": connectionId,
  //         };
  //
  //         if (!selectedPlatformIds.contains(p.id)) {
  //           selectedPlatformIds.add(p.id);
  //         }
  //       }
  //     }
  //
  //     if (mounted) {
  //       setState(() {});
  //     }
  //   } catch (e) {
  //     print("LOAD CONNECTED PLATFORMS ERROR => $e");
  //   }
  // }

  Future<void> loadConnectedPlatforms() async {
    try {
      print("========================================");
      print("LOAD CONNECTED PLATFORMS START");
      print("========================================");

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

      // if (data == null) {
      //   print("CONNECTED PLATFORM RESPONSE NULL");
      //   return;
      // }
      //
      // if (data is! List) {
      //   print("CONNECTED PLATFORM RESPONSE IS NOT LIST");
      //   return;
      // }
      //
      // print("TOTAL CONNECTED PLATFORMS => ${data.length}");
      //
      // /// CLEAR OLD SELECTED IDS
      // selectedPlatformIds.clear();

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

        if (platform == null || platform.isEmpty) {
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
    // CrossPostPlatform(
    //   id: 'allneeda',
    //   name: 'Allneeda',
    //   icon: 'assets/images/share/allneeda.png',
    //   isSelected: true,
    //   isConnected: true,
    // ),
    CrossPostPlatform(
      id: 'facebook',
      name: 'Facebook',
      subtitle: 'Share with your Facebook audience',

      icon: 'assets/images/share/facebook.png',
      isConnected: false,
      isSelected: false,
    ),
    CrossPostPlatform(
      id: 'instagram',
      name: 'Instagram',
      subtitle: 'Post to your Instagram profile',
      icon: 'assets/images/share/instagram.png',
      isConnected: false,
      isSelected: false,
    ),
    CrossPostPlatform(
      id: 'tiktok',
      name: 'TikTok',
      subtitle: 'Share your video on TikTok',
      icon: 'assets/images/share/tiktok.png',
      isConnected: false,
      isSelected: false,
    ),
    CrossPostPlatform(
      id: 'x',
      name: 'X',
      subtitle: 'Share as a post on X',
      icon: 'assets/images/share/x.png',
      isConnected: false,
      isSelected: false,
    ),
    CrossPostPlatform(
      id: 'youtube',
      name: 'YouTube',
      subtitle: 'Share your video on YouTube',
      icon: 'assets/images/share/y.png',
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
        // await connectFacebook(
        //   context: context,
        //   item: item,
        //   refreshUi: refreshUi,
        // );
        break;
      case 'instagram':
        // await connectInstagram(
        //   context: context,
        //   item: item,
        //   refreshUi: refreshUi,
        // );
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
      // case 'snapchat':
      //   await connectSnapchat(
      //     context: context,
      //     item: item,
      //     refreshUi: refreshUi,
      //   );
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

  // Future<void> connectYouTube({
  //   required BuildContext context,
  //   required CrossPostPlatform item,
  //   required VoidCallback refreshUi,
  // }) async {
  //   try {
  //     item.isConnecting = true;
  //     refreshUi();
  //
  //     const String connectUrl =
  //         "https://api-dev.allneeda.com/cross-posting/api/social/connect/youtube";
  //
  //     print("YOUTUBE STEP 1 => Opening Web Auth");
  //     print("YOUTUBE URL => $connectUrl");
  //
  //     final result = await FlutterWebAuth2.authenticate(
  //       url: connectUrl,
  //       callbackUrlScheme: "allneeda",
  //     );
  //
  //     print("YOUTUBE CALLBACK RESULT => $result");
  //
  //     final uri = Uri.parse(result);
  //
  //     print("YOUTUBE CALLBACK URI => $uri");
  //     print("YOUTUBE QUERY PARAMS => ${uri.queryParameters}");
  //
  //     final status = uri.queryParameters["status"];
  //     final message = uri.queryParameters["message"];
  //
  //     if (status == "success") {
  //       final userId = uri.queryParameters["userId"];
  //       final connectionId = uri.queryParameters["connectionId"];
  //
  //       print("YOUTUBE SUCCESS userId => $userId");
  //       print("YOUTUBE SUCCESS connectionId => $connectionId");
  //
  //       /// SAVE FOR PUBLISH API
  //       item.meta = {
  //         "userId": userId,
  //         "connectionId": connectionId,
  //       };
  //
  //       /// CONNECTED + SELECTED
  //       item.isConnected = true;
  //       item.isSelected = true;
  //
  //       if (!selectedPlatformIds.contains(item.id)) {
  //         selectedPlatformIds.add(item.id);
  //       }
  //
  //       print("YOUTUBE SELECTED IDS => $selectedPlatformIds");
  //
  //       if (context.mounted) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           const SnackBar(
  //             content: Text("YouTube connected successfully"),
  //           ),
  //         );
  //       }
  //     } else {
  //       throw Exception(message ?? "YouTube connection failed");
  //     }
  //   } catch (e) {
  //     print("YOUTUBE CONNECT ERROR => $e");
  //
  //     if (context.mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text(e.toString())),
  //       );
  //     }
  //   } finally {
  //     item.isConnecting = false;
  //     refreshUi();
  //   }
  // }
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

                // 'https://www.facebook.com/v18.0/dialog/oauth',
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
      'https://flyweistechnologies.com/api/api/v2/crossPosting/verifyInstagramToken',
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

  // Future<void> connectX({
  //   required BuildContext context,
  //   required CrossPostPlatform item,
  //   required VoidCallback refreshUi,
  // }) async {
  //   try {
  //     item.isConnecting = true;
  //     refreshUi();
  //
  //     final dio = Dio();
  //
  //     const String generateAuthUrlApi =
  //         "https://flyweistechnologies.com/api/api/v2/crossPosting/generateTwitterAuthUrl";
  //
  //     const String verifyTwitterTokenApi =
  //         "https://flyweistechnologies.com/api/api/v2/crossPosting/verifyTwitterToken";
  //
  //     print("X STEP 1 => calling generateTwitterAuthUrl");
  //
  //     final response = await dio.get(generateAuthUrlApi);
  //
  //     print("X AUTH RESPONSE => ${response.data}");
  //
  //     final dynamic responseData = response.data;
  //
  //     String? authUrl;
  //
  //     if (responseData is Map<String, dynamic>) {
  //       if (responseData["authUrl"] != null) {
  //         authUrl = responseData["authUrl"]?.toString();
  //       } else if (responseData["message"] is Map<String, dynamic>) {
  //         authUrl = responseData["message"]["authUrl"]?.toString();
  //       }
  //     }
  //
  //     print("X PARSED AUTH URL => $authUrl");
  //
  //     if (authUrl == null || authUrl.isEmpty) {
  //       throw Exception("Auth URL not found from backend");
  //     }
  //
  //     if (authUrl.contains("client_id=undefined") ||
  //         authUrl.contains("redirect_uri=undefined")) {
  //       throw Exception(
  //         "Backend auth URL is invalid. client_id or redirect_uri is missing.",
  //       );
  //     }
  //
  //     print("X STEP 2 => opening auth page");
  //
  //     final result = await FlutterWebAuth2.authenticate(
  //       url: authUrl,
  //       callbackUrlScheme: "allneeda",
  //     );
  //
  //     print("X CALLBACK RESULT => $result");
  //
  //     final uri = Uri.parse(result);
  //
  //     final code = uri.queryParameters["code"];
  //     final status = uri.queryParameters["status"];
  //     final error = uri.queryParameters["error"];
  //     final message = uri.queryParameters["message"];
  //     final accessToken = uri.queryParameters["accessToken"];
  //
  //     print("X CALLBACK code => $code");
  //     print("X CALLBACK status => $status");
  //     print("X CALLBACK error => $error");
  //     print("X CALLBACK message => $message");
  //     print("X CALLBACK accessToken => $accessToken");
  //
  //     if (error != null && error.isNotEmpty) {
  //       throw Exception(message ?? error);
  //     }
  //
  //     if (status != null && status == "failed") {
  //       throw Exception(message ?? "X connection failed");
  //     }
  //
  //     /// CASE 1: backend deep link me accessToken bhej raha ho
  //     if (accessToken != null && accessToken.isNotEmpty) {
  //       print("X STEP 3 => sending accessToken to backend");
  //       await _sendTwitterTokenToBackend(
  //         accessToken: accessToken,
  //       );
  //     }
  //
  //     /// CASE 2: backend deep link me code bhej raha ho
  //     else if (code != null && code.isNotEmpty) {
  //       print("X STEP 3 => sending code to backend");
  //
  //       final verifyResponse = await dio.post(
  //         verifyTwitterTokenApi,
  //         data: {
  //           "code": code,
  //         },
  //       );
  //
  //       print("X VERIFY RESPONSE => ${verifyResponse.data}");
  //     }
  //     /// CASE 3: backend callback me hi token save kar raha ho
  //     else if (status == "success") {
  //       print("X STEP 3 => backend already handled callback/token");
  //     } else {
  //       throw Exception("Authorization code or token not found");
  //     }
  //
  //     _markConnected(item: item);
  //
  //     if (context.mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text("X connected successfully")),
  //       );
  //     }
  //   } catch (e) {
  //     print("X ERROR => $e");
  //
  //     if (context.mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text(e.toString())),
  //       );
  //     }
  //   } finally {
  //     item.isConnecting = false;
  //     refreshUi();
  //   }
  // }
  // Future<void> connectX({
  //   required BuildContext context,
  //   required CrossPostPlatform item,
  //   required VoidCallback refreshUi,
  // }) async {
  //   try {
  //     item.isConnecting = true;
  //     refreshUi();
  //
  //     final dio = Dio();
  //
  //     const String connectApi =
  //         "https://api-dev.allneeda.com/cross-posting/api/social/connect/x";
  //
  //     print("X CONNECT API CALLING...");
  //
  //     final response = await dio.get(connectApi);
  //
  //     print("X CONNECT RESPONSE => ${response.data}");
  //
  //     final data = response.data;
  //
  //     if (data == null || data["connection"] == null) {
  //       throw Exception("Invalid response from server");
  //     }
  //
  //     final connection = data["connection"];
  //
  //     /// 🔥 SAVE THESE FOR FUTURE (publish API)
  //     final String userId = connection["userId"];
  //     final String connectionId = connection["_id"];
  //
  //     print("X userId => $userId");
  //     print("X connectionId => $connectionId");
  //
  //     /// OPTIONAL: store locally (recommended)
  //     item.meta = {
  //       "userId": userId,
  //       "connectionId": connectionId,
  //     };
  //
  //     /// ✅ Mark connected + selected
  //     item.isConnected = true;
  //     item.isSelected = true;
  //
  //     if (!selectedPlatformIds.contains(item.id)) {
  //       selectedPlatformIds.add(item.id);
  //     }
  //
  //     if (context.mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text("X connected successfully")),
  //       );
  //     }
  //   } catch (e) {
  //     print("X CONNECT ERROR => $e");
  //
  //     if (context.mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text(e.toString())),
  //       );
  //     }
  //   } finally {
  //     item.isConnecting = false;
  //     refreshUi();
  //   }
  // }

  // Future<void> connectX({
  //   required BuildContext context,
  //   required CrossPostPlatform item,
  //   required VoidCallback refreshUi,
  // }) async {
  //   try {
  //     item.isConnecting = true;
  //     refreshUi();
  //
  //     const String connectUrl =
  //         "https://api-dev.allneeda.com/cross-posting/api/social/connect/x";
  //
  //     print("X STEP 1 => Opening Web Auth");
  //     print("X URL => $connectUrl");
  //
  //     /// ✅ IMPORTANT: open in web auth (NOT Dio)
  //     final result = await FlutterWebAuth2.authenticate(
  //       url: connectUrl,
  //       callbackUrlScheme: "allneeda",
  //     );
  //
  //     print("X CALLBACK RESULT => $result");
  //
  //     final uri = Uri.parse(result);
  //
  //     print("X CALLBACK URI => $uri");
  //     print("X QUERY PARAMS => ${uri.queryParameters}");
  //
  //     final status = uri.queryParameters["status"];
  //     final message = uri.queryParameters["message"];
  //
  //     /// 🔥 SUCCESS CASE
  //     if (status == "success") {
  //       print("X CONNECT SUCCESS");
  //
  //       /// ⚠️ backend may or may not send these
  //       final userId = uri.queryParameters["userId"];
  //       final connectionId = uri.queryParameters["connectionId"];
  //
  //       print("X userId => $userId");
  //       print("X connectionId => $connectionId");
  //
  //       /// store safely (nullable)
  //       item.meta = {
  //         "userId": userId,
  //         "connectionId": connectionId,
  //       };
  //
  //       item.isConnected = true;
  //       item.isSelected = true;
  //
  //       if (!selectedPlatformIds.contains(item.id)) {
  //         selectedPlatformIds.add(item.id);
  //       }
  //
  //       if (context.mounted) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           const SnackBar(content: Text("X connected successfully")),
  //         );
  //       }
  //     } else {
  //       throw Exception(message ?? "X connection failed");
  //     }
  //   } catch (e) {
  //     print("X CONNECT ERROR => $e");
  //
  //     if (context.mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text(e.toString())),
  //       );
  //     }
  //   } finally {
  //     item.isConnecting = false;
  //     refreshUi();
  //   }
  // }
  // Future<void> connectX({
  //   required BuildContext context,
  //   required CrossPostPlatform item,
  //   required VoidCallback refreshUi,
  // }) async {
  //   try {
  //     item.isConnecting = true;
  //     refreshUi();
  //
  //     const String connectUrl =
  //         "https://api-dev.allneeda.com/cross-posting/api/social/connect/x";
  //
  //     print("X STEP 1 => Opening Web Auth");
  //     print("X URL => $connectUrl");
  //
  //     final result = await FlutterWebAuth2.authenticate(
  //       url: connectUrl,
  //       callbackUrlScheme: "allneeda",
  //     );
  //
  //     print("X CALLBACK RESULT => $result");
  //
  //     final uri = Uri.parse(result);
  //
  //     print("X CALLBACK URI => $uri");
  //     print("X QUERY PARAMS => ${uri.queryParameters}");
  //
  //     final status = uri.queryParameters["status"];
  //     final message = uri.queryParameters["message"];
  //
  //     if (status == "success") {
  //       final userId = uri.queryParameters["userId"];
  //       final connectionId = uri.queryParameters["connectionId"];
  //
  //       print("X SUCCESS userId => $userId");
  //       print("X SUCCESS connectionId => $connectionId");
  //
  //       item.meta = {
  //         "userId": userId,
  //         "connectionId": connectionId,
  //       };
  //
  //       item.isConnected = true;
  //       item.isSelected = true;
  //
  //       if (!selectedPlatformIds.contains(item.id)) {
  //         selectedPlatformIds.add(item.id);
  //       }
  //
  //       if (context.mounted) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           const SnackBar(content: Text("X connected successfully")),
  //         );
  //       }
  //     } else {
  //       throw Exception(message ?? "X connection failed");
  //     }
  //   } catch (e) {
  //     print("X CONNECT ERROR => $e");
  //
  //     if (context.mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text(e.toString())),
  //       );
  //     }
  //   } finally {
  //     item.isConnecting = false;
  //     refreshUi();
  //   }
  // }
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
              // if (e.id == 'allneeda') return true;
              // return e.isConnected;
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
                                    // final canToggle =
                                    //     item.id == 'allneeda' || item.isConnected;

                                    final canToggle = item.isConnected;

                                    if (!canToggle) return;

                                    item.isSelected = !item.isSelected;
                                    setModalState(() {});
                                  },
                                  // onConnect: item.id == 'facebook' &&
                                  //     !item.isConnected
                                  //     ? () => connectFacebook(item)
                                  //     : null,
                                  //     onConnect: !item.isConnected
                                  //         ? () async {
                                  //       if (item.id == 'facebook') {
                                  //         await connectFacebook(item);
                                  //         setModalState(() {});
                                  //       } else if (item.id == 'instagram') {
                                  //         await connectInstagram(item);
                                  //         setModalState(() {});
                                  //       }
                                  //     }
                                  //         : null,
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

                              SizedBox(height: 10.h),

                              // /// You may also connect
                              // Padding(
                              //   padding: EdgeInsets.symmetric(horizontal: 22.w),
                              //   child: Align(
                              //     alignment: Alignment.centerLeft,
                              //     child: Text(
                              //       'You may also connect',
                              //       style: TextStyle(
                              //         color: Colors.white,
                              //         fontSize: 15.sp,
                              //         fontWeight: FontWeight.w700,
                              //       ),
                              //     ),
                              //   ),
                              // ),
                              //
                              // SizedBox(height: 14.h),
                              //
                              // Padding(
                              //   padding: EdgeInsets.symmetric(horizontal: 20.w),
                              //   child: Container(
                              //     padding: EdgeInsets.symmetric(
                              //       horizontal: 0.w,
                              //       vertical: 4.h,
                              //     ),
                              //     child: Row(
                              //       children: [
                              //         Container(
                              //           width: 62.w,
                              //           height: 62.w,
                              //           decoration: const BoxDecoration(
                              //             shape: BoxShape.circle,
                              //             color: Color(0xFF1D9BF0),
                              //           ),
                              //           child: Center(
                              //             child: ClipRRect(
                              //               borderRadius:
                              //               BorderRadius.circular(100.r),
                              //               child: Image.asset(
                              //                 'assets/images/share/telegram.png',
                              //                 width: 62.w,
                              //                 height: 62.w,
                              //                 fit: BoxFit.cover,
                              //               ),
                              //             ),
                              //           ),
                              //         ),
                              //         SizedBox(width: 16.w),
                              //         Expanded(
                              //           child: Column(
                              //             crossAxisAlignment:
                              //             CrossAxisAlignment.start,
                              //             children: [
                              //               Text(
                              //                 'Telegram',
                              //                 style: TextStyle(
                              //                   color: Colors.white,
                              //                   fontSize: 16.sp,
                              //                   fontWeight: FontWeight.w600,
                              //                 ),
                              //               ),
                              //               SizedBox(height: 2.h),
                              //               Text(
                              //                 'Connect Telegram for cross posting',
                              //                 style: TextStyle(
                              //                   color: Colors.white70,
                              //                   fontSize: 13.sp,
                              //                   fontWeight: FontWeight.w400,
                              //                 ),
                              //               ),
                              //             ],
                              //           ),
                              //         ),
                              //         Container(
                              //           decoration: BoxDecoration(
                              //             color: const Color(0xFFE11D2E),
                              //             borderRadius:
                              //             BorderRadius.circular(22.r),
                              //           ),
                              //           child: TextButton(
                              //             onPressed: () async {
                              //               log('Connect Telegram clicked');
                              //               await connectTelegram(
                              //                 context: context,
                              //                 text: 'Check out my post on Allneeda',
                              //                 url: 'https://post-link.com',
                              //               );
                              //             },
                              //             style: TextButton.styleFrom(
                              //               padding: EdgeInsets.symmetric(
                              //                 horizontal: 22.w,
                              //                 vertical: 10.h,
                              //               ),
                              //               minimumSize: Size.zero,
                              //               tapTargetSize:
                              //               MaterialTapTargetSize.shrinkWrap,
                              //             ),
                              //             child: Text(
                              //               'Connect',
                              //               style: TextStyle(
                              //                 color: Colors.white,
                              //                 fontSize: 14.sp,
                              //                 fontWeight: FontWeight.w600,
                              //               ),
                              //             ),
                              //           ),
                              //         ),
                              //       ],
                              //     ),
                              //   ),
                              // ),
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

  // Future<void> _sendFacebookTokenToBackend({
  //   required String accessToken,
  // }) async {
  //   try {
  //     final dio = Dio();
  //
  //     const String url =
  //         "https://flyweistechnologies.com/api/api/v2/user/updateProfile";
  //
  //     final response = await dio.put(
  //       url,
  //       data: {
  //         "facebookAccessToken": accessToken,
  //       },
  //       options: Options(
  //         headers: {
  //           "Content-Type": "application/json",
  //
  //           /// 🔴 यहाँ अपना login user token डालना है
  //           "Authorization": "Bearer YOUR_LOGIN_TOKEN",
  //         },
  //       ),
  //     );
  //
  //     log("Facebook Token Sent: ${response.data}");
  //
  //     if (response.data["success"] == true) {
  //       log("Facebook connected successfully");
  //     } else {
  //       throw Exception(response.data["message"]);
  //     }
  //   } catch (e) {
  //     log("Facebook backend error: $e");
  //     rethrow;
  //   }
  // }

  /// Example Post API payload usage
  // Future<void> createPostApi() async {
  //   final payload = {
  //     "caption": "My post",
  //     "shareTo": selectedPlatformIds,
  //   };
  //
  //   log('Create Post Payload: $payload');
  // }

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

  List<Object>? _buildBusinessTagPayload() {
    final name = _selectedBusinessName?.trim() ?? '';
    final sendAsName = _selectedBusinessTagIsStatic ||
        (name.isNotEmpty &&
            BusinessTagMasterData.sendsNameToApi(
              BusinessTag(id: 0, name: name),
            ));
    if (sendAsName) {
      return name.isNotEmpty ? <Object>[name] : null;
    }
    if (_selectedBusinessTagId != null && _selectedBusinessTagId! > 0) {
      return <Object>[_selectedBusinessTagId!];
    }
    return null;
  }

  Future<void> _openBusinessSheet() async {
    final result = await TagBusinessBottomSheet.show(
      context,
      initialSelectedIds: _selectedBusinessTagId != null
          ? [_selectedBusinessTagId!]
          : const [],
    );

    if (result != null && mounted) {
      final tag = result.selected.isNotEmpty ? result.selected.first : null;
      setState(() {
        _selectedBusinessTagIsStatic =
            tag != null && BusinessTagMasterData.sendsNameToApi(tag);
        _selectedBusinessTagId =
            tag != null && !_selectedBusinessTagIsStatic && tag.id > 0
            ? tag.id
            : null;
        _selectedBusinessName = tag?.name.trim();
        _selectedBusiness = result.displayLabel.isNotEmpty
            ? result.displayLabel
            : null;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadConnectedPlatforms();

    _cameraManager = SocialCameraManager();
    _provider = SocialCreateProvider();

    _voteQuestionController = TextEditingController(
      text: widget.voteState?.question ?? '',
    );
    if (widget.voteState != null && widget.voteState!.options.isNotEmpty) {
      for (
        int i = 0;
        i < widget.voteState!.options.length &&
            i < _voteOptionControllers.length;
        i++
      ) {
        _voteOptionControllers[i].text = widget.voteState!.options[i];
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_selectedMediaIndex < _videos.length && _videos.isNotEmpty) {
        await _initPreviewVideo(_videos[_selectedMediaIndex].path);
      }
      await _ensureOverlayNormalizationForVideos();
      await _clearLocationIfPermissionDenied();
    });

    if (widget.postToEdit != null) {
      final post = widget.postToEdit!;
      _titleController.text = post.title;
      _captionController.text = post.caption ?? post.title;
      _hashtagController.text = post.hashtag ?? '';
      _downloadAndSetMedia(post);
      _selectedEffect = widget.initialEffect;
    } else {
      _images = List.from(widget.selectedImages);
      _videos = List.from(widget.selectedVideos);
      _initTextOverlaysFromNavigation();
      _textPostContent = widget.textPostContent;
      _textPostTemplateIndex = widget.textPostTemplateIndex;
      _textPostBgColor = widget.textPostBgColor;
      _selectedEffect = widget.initialEffect;
      if (widget.initialCaption != null)
        _captionController.text = widget.initialCaption!;
      if (widget.initialHashtag != null)
        _hashtagController.text = widget.initialHashtag!;
      if (widget.initialLocation != null) _location = widget.initialLocation;
    }

    // If an initial song was passed (e.g. from camera flow), pre-fill it so
    // music chosen earlier is preserved here (for both image and video posts).
    if (widget.initialSong != null) {
      _selectedSong = widget.initialSong;
    }

    Future.microtask(() async {
      await GlobalAudioController.stopAll();
    });
  }

  void _onVoteQuestionChanged(String value) {
    setState(() {});
  }

  void _addVoteOption() {
    if (_voteOptionControllers.length >= 5) {
      AppSnackbar.showError('Maximum 5 options allowed.', context: context);
      return;
    }
    setState(() {
      _voteOptionControllers.add(TextEditingController());
    });
  }

  void _removeVoteOption(int index) {
    if (_voteOptionControllers.length <= 2) {
      AppSnackbar.showError('Minimum 2 options required.', context: context);
      return;
    }
    setState(() {
      final controller = _voteOptionControllers.removeAt(index);
      controller.dispose();
    });
  }

  Future<void> _downloadAndSetMedia(ReelModel post) async {
    _isDownloadingMedia.value = true;
    try {
      final tempDir = Directory.systemTemp;
      final cacheDir = Directory('${tempDir.path}/post_media_cache');
      if (!await cacheDir.exists()) await cacheDir.create(recursive: true);

      final List<SelectedImage> downloadedImages = [];
      for (int i = 0; i < post.image.length; i++) {
        final url = post.image[i];
        if (url.startsWith('http')) {
          try {
            final filePath =
                '${cacheDir.path}/image_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
            final response = await _dio.download(url, filePath);
            if (response.statusCode == 200 && await File(filePath).exists()) {
              downloadedImages.add(SelectedImage(id: url, path: filePath));
            } else {
              downloadedImages.add(SelectedImage(id: url, path: url));
            }
          } catch (e) {
            downloadedImages.add(SelectedImage(id: url, path: url));
          }
        } else {
          downloadedImages.add(SelectedImage(id: url, path: url));
        }
      }

      final List<SelectedVideo> downloadedVideos = [];
      for (int i = 0; i < post.videoUrl.length; i++) {
        final url = post.videoUrl[i];
        if (url.startsWith('http')) {
          try {
            final filePath =
                '${cacheDir.path}/video_${DateTime.now().millisecondsSinceEpoch}_$i.mp4';
            final response = await _dio.download(url, filePath);
            if (response.statusCode == 200 && await File(filePath).exists()) {
              downloadedVideos.add(SelectedVideo(id: url, path: filePath));
            } else {
              downloadedVideos.add(SelectedVideo(id: url, path: url));
            }
          } catch (e) {
            downloadedVideos.add(SelectedVideo(id: url, path: url));
          }
        } else {
          downloadedVideos.add(SelectedVideo(id: url, path: url));
        }
      }

      if (mounted) {
        setState(() {
          _images = downloadedImages;
          _videos = downloadedVideos;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _images = post.image
              .map((url) => SelectedImage(id: url, path: url))
              .toList();
          _videos = post.videoUrl
              .map((url) => SelectedVideo(id: url, path: url))
              .toList();
        });
      }
    } finally {
      _isDownloadingMedia.value = false;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _captionController.dispose();
    _hashtagController.dispose();
    _linkController.dispose();
    _voteQuestionController.dispose();
    for (var controller in _voteOptionControllers) {
      controller.dispose();
    }
    _isPostingNotifier.dispose();
    _isSavingDraftNotifier.dispose();
    _isDownloadingMedia.dispose();
    _previewVideoController?.dispose();
    _previewVideoController = null;
    _dio.close();
    super.dispose();
  }

  Future<void> _initPreviewVideo(String path) async {
    if (_previewVideoPath == path && _previewVideoController != null) return;
    _previewVideoController?.dispose();
    _previewVideoController = null;
    _previewVideoPath = null;
    if (path.isEmpty) {
      if (mounted) setState(() {});
      return;
    }
    final isNetwork = path.startsWith('http');
    final controller = isNetwork
        ? VideoPlayerController.networkUrl(Uri.parse(path))
        : VideoPlayerController.file(File(path));
    _previewVideoPath = path;
    _previewVideoController = controller;
    if (mounted) setState(() {});
    try {
      await controller.initialize();
      if (mounted && _previewVideoPath == path) {
        setState(() {});
        controller.setLooping(true);
        controller.play();
      } else {
        controller.dispose();
      }
    } catch (_) {
      if (mounted && _previewVideoPath == path) {
        _previewVideoController = null;
        _previewVideoPath = null;
        setState(() {});
      } else {
        controller.dispose();
      }
    }
  }

  void _disposePreviewVideo() {
    _previewVideoController?.dispose();
    _previewVideoController = null;
    _previewVideoPath = null;
  }

  void _removeImage(String imageId) {
    setState(() {
      _images.removeWhere((img) => img.id == imageId);
      final total = _videos.length + _images.length;
      _selectedMediaIndex = total > 0
          ? _selectedMediaIndex.clamp(0, total - 1)
          : 0;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_selectedMediaIndex < _videos.length && _videos.isNotEmpty) {
        _initPreviewVideo(_videos[_selectedMediaIndex].path);
      } else {
        _disposePreviewVideo();
      }
    });
  }

  void _removeVideo(String videoId) {
    setState(() {
      _videos.removeWhere((vid) => vid.id == videoId);
      final total = _videos.length + _images.length;
      _selectedMediaIndex = total > 0
          ? _selectedMediaIndex.clamp(0, total - 1)
          : 0;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_selectedMediaIndex < _videos.length && _videos.isNotEmpty) {
        _initPreviewVideo(_videos[_selectedMediaIndex].path);
      } else {
        _disposePreviewVideo();
      }
    });

    // If there is no video left, music can remain; no change needed here
  }

  // Widget _buildMainPreviewContent() {
  //   // Audio post: show dedicated audio preview (colored bg, mic icon, play)
  //   if (widget.audioPath != null && widget.audioPath!.isNotEmpty) {
  //     return CreatePostAudioPreview(
  //       audioPath: widget.audioPath!,
  //       audioBgHex: widget.audioBg,
  //     );
  //   }
  //
  //   final total = _videos.length + _images.length;
  //   if (total == 0) {
  //     return Center(
  //       child: Icon(
  //         Icons.add_photo_alternate_outlined,
  //         size: 64.w,
  //         color: Colors.white38,
  //       ),
  //     );
  //   }
  //   final index = _selectedMediaIndex.clamp(0, total - 1);
  //   if (index < _videos.length) {
  //     final video = _videos[index];
  //     final isCurrentVideo =
  //         _previewVideoPath == video.path &&
  //             _previewVideoController != null &&
  //             _previewVideoController!.value.isInitialized;
  //     if (isCurrentVideo) {
  //       return Stack(
  //         fit: StackFit.expand,
  //         alignment: Alignment.center,
  //         children: [
  //           Center(
  //             child: AspectRatio(
  //               aspectRatio: _previewVideoController!.value.aspectRatio,
  //               child: VideoPlayer(_previewVideoController!),
  //             ),
  //           ),
  //           Positioned(
  //             left: 8.w,
  //             bottom: 8.h,
  //             child: Container(
  //               padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
  //               decoration: BoxDecoration(
  //                 color: const Color(0xFFFF467E),
  //                 borderRadius: BorderRadius.circular(6.r),
  //               ),
  //               child: Text(
  //                 'VIDEO',
  //                 style: AppTypography.bodySmall.copyWith(
  //                   color: Colors.white,
  //                   fontWeight: FontWeight.w600,
  //                   fontSize: 10.sp,
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ],
  //       );
  //     }
  //     return Stack(
  //       fit: StackFit.expand,
  //       children: [
  //         Center(
  //           child: SizedBox(
  //             width: 32.w,
  //             height: 32.w,
  //             child: ThemedLoader(strokeWidth: 2),
  //           ),
  //         ),
  //         Positioned(
  //           left: 8.w,
  //           bottom: 8.h,
  //           child: Container(
  //             padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
  //             decoration: BoxDecoration(
  //               color: const Color(0xFFFF467E),
  //               borderRadius: BorderRadius.circular(6.r),
  //             ),
  //             child: Text(
  //               'VIDEO',
  //               style: AppTypography.bodySmall.copyWith(
  //                 color: Colors.white,
  //                 fontWeight: FontWeight.w600,
  //                 fontSize: 10.sp,
  //               ),
  //             ),
  //           ),
  //         ),
  //       ],
  //     );
  //   }
  //   final imageIndex = index - _videos.length;
  //   final image = _images[imageIndex];
  //   final path = image.path;
  //   // return Center(
  //   //   child: path.startsWith('assets/')
  //   //       ? Image.asset(path, fit: BoxFit.contain)
  //   //       : path.startsWith('http')
  //   //       ? Image.network(path, fit: BoxFit.contain)
  //   //       : Image.file(File(path), fit: BoxFit.contain),
  //   // );
  //   return SizedBox.expand(
  //     child: path.startsWith('assets/')
  //         ? Image.asset(path, fit: BoxFit.cover)
  //         : path.startsWith('http')
  //         ? Image.network(path, fit: BoxFit.cover)
  //         : Image.file(File(path), fit: BoxFit.cover),
  //   );
  // }
  static const String _cameraSwitchIconPath =
      'assets/icons/social/social_create_camera_switch.svg';
  static const String _flashIconPath =
      'assets/icons/social/social_create_flash.svg';
  static const String _textIconPath =
      'assets/icons/social/social_create_text.svg';
  static const String _musicIconPath =
      'assets/icons/social/social_create_music.svg';

  // Future<void> _onTextTap() async {
  //   // Use the extracted text overlay editor
  //   //  Navigator.push(
  //   //   context,
  //   //   MaterialPageRoute(
  //   //     builder: (_) => InstaTextEditor(image: "",),
  //   //   ),
  //   // );
  //
  //   if (context.mounted) {
  //     context.push(AppRoutes.socialTextPostCompose);
  //   }
  //
  //   // final result = await SocialTextOverlayEditor.show(context);
  //   // if (result != null) {
  //   //   _provider.addOverlayText(result);
  //   // }
  // }

  // Future<void> _onTextTap() async {
  //   final result = await Navigator.push<SocialTextOverlayItem>(
  //     context,
  //     MaterialPageRoute(
  //       builder: (_) => SocialCameraTextEditorPage(
  //         cameraController: _cameraManager.cameraController,
  //       ),
  //     ),
  //   );
  //
  //   if (!mounted) return;
  //
  //   if (result != null) {
  //     _provider.addOverlayText(result);
  //   }
  // }

  bool get _isAudioPost =>
      widget.audioPath != null && widget.audioPath!.isNotEmpty;

  Color _parseAudioBgColor() {
    final hex = widget.audioBg;
    if (hex == null || !hex.startsWith('#') || hex.length < 7) {
      return const Color(0xFFFF8383);
    }
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFFFF8383);
    }
  }

  void _initTextOverlaysFromNavigation() {
    _overlayPerMediaIndex.clear();
    final perIndex = widget.initialTextOverlaysPerIndex;
    if (perIndex != null && perIndex.isNotEmpty) {
      _overlayPerMediaIndex.addAll(perIndex);
    } else if (widget.initialTextOverlays.isNotEmpty) {
      final overlays = widget.initialTextOverlays;
      if (overlays.length == 1) {
        final index = _videos.isNotEmpty ? 0 : _videos.length;
        _overlayPerMediaIndex[index] = overlays.first;
      } else {
        for (var i = 0; i < overlays.length; i++) {
          _overlayPerMediaIndex[i] = overlays[i];
        }
      }
    }
    _syncTextOverlayListFromMap();
  }

  void _syncTextOverlayListFromMap() {
    _textOverlays = _overlayPerMediaIndex.values.toList();
  }

  List<SocialTextOverlayItem> _textOverlaysForMediaIndex(int index) {
    final overlay = _overlayPerMediaIndex[index];
    return overlay != null ? [overlay] : const [];
  }

  SocialTextOverlayItem? _overlayItemForTextEdit({
    SocialTextOverlayItem? editItem,
  }) {
    if (editItem != null) return editItem;
    final forCurrentMedia = _overlayPerMediaIndex[_selectedMediaIndex];
    if (forCurrentMedia != null) return forCurrentMedia;
    if (_textOverlays.isNotEmpty) return _textOverlays.last;
    final content = _textPostContent ?? widget.textPostContent;
    if (content == null || content.trim().isEmpty) return null;
    try {
      final list = jsonDecode(content) as List;
      if (list.isEmpty) return null;
      final first = list.first;
      if (first is Map<String, dynamic>) {
        return SocialTextOverlayItem.fromJson(first);
      }
      if (first is Map) {
        return SocialTextOverlayItem.fromJson(
          Map<String, dynamic>.from(first),
        );
      }
    } catch (_) {}
    return null;
  }

  String? get _activeTextPostContent =>
      _textPostContent ?? widget.textPostContent;

  Future<void> _onTextPostAaTap({SocialTextOverlayItem? editItem}) async {
    final existing = _overlayItemForTextEdit(editItem: editItem);

    // Use template-only background so baked-in cover text does not show behind the editor.
    final bgFile = await TextPostCoverGenerator.generateBackgroundOnly(
      templateIndex: _textPostTemplateIndex,
      initialBgColor: _textPostBgColor,
    );
    final backgroundPath = bgFile?.path ??
        (_images.isNotEmpty ? _images.first.path : null);

    final result = await Navigator.push<SocialTextOverlayItem>(
      context,
      MaterialPageRoute(
        builder: (_) => SocialCameraTextEditorPage(
          item: existing,
          backgroundMediaPath: backgroundPath,
        ),
      ),
    );

    if (!mounted || result == null) return;

    final updatedContent = jsonEncode([
      {...result.toJson(), 'id': result.id},
    ]);

    final coverFile = await TextPostCoverGenerator.generate(
      textPostContent: updatedContent,
      templateIndex: _textPostTemplateIndex,
      initialBgColor: _textPostBgColor,
    );

    if (!mounted) return;

    setState(() {
      _textPostContent = updatedContent;
      _textOverlays = [];
      if (coverFile != null && _images.isNotEmpty) {
        _images[0] = SelectedImage(
          id: _images[0].id,
          path: coverFile.path,
        );
      }
    });
  }

  Future<void> _onTextTap({SocialTextOverlayItem? editItem}) async {
    if (widget.isTextPost) {
      await _onTextPostAaTap(editItem: editItem);
      return;
    }

    if (_isAudioPost) {
      final result = await Navigator.push<SocialTextOverlayItem>(
        context,
        MaterialPageRoute(
          builder: (_) => SocialCameraTextEditorPage(
            item: _overlayItemForTextEdit(editItem: editItem),
            backgroundColor: _parseAudioBgColor(),
          ),
        ),
      );

      if (!mounted || result == null) return;

      final positioned = await Navigator.push<SocialTextOverlayItem>(
        context,
        MaterialPageRoute(
          builder: (_) => SocialAudioTextOverlayPreviewPage(
            audioPath: widget.audioPath!,
            audioBgHex: widget.audioBg,
            overlay: result,
          ),
        ),
      );

      if (!mounted || positioned == null) return;

      setState(() {
        _overlayPerMediaIndex[0] = positioned;
        _syncTextOverlayListFromMap();
      });
      return;
    }

    final total = _videos.length + _images.length;
    if (total == 0) return;

    final index = _selectedMediaIndex.clamp(0, total - 1);
    String? backgroundMediaPath;
    if (index < _videos.length) {
      backgroundMediaPath = _videos[index].path;
    } else {
      final imageIndex = index - _videos.length;
      if (imageIndex >= 0 && imageIndex < _images.length) {
        backgroundMediaPath = _images[imageIndex].path;
      }
    }

    final result = await Navigator.push<SocialTextOverlayItem>(
      context,
      MaterialPageRoute(
        builder: (_) => SocialCameraTextEditorPage(
          item: _overlayItemForTextEdit(editItem: editItem),
          backgroundMediaPath: backgroundMediaPath,
        ),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      _overlayPerMediaIndex[_selectedMediaIndex] = result;
      _syncTextOverlayListFromMap();
    });
  }

  void _setSkipCompositedOverlayForVideoAt(int videoIndex, bool value) {
    if (videoIndex < 0 || videoIndex >= _videos.length) return;
    final v = _videos[videoIndex];
    setState(() {
      _videos[videoIndex] = SelectedVideo(
        id: v.id,
        path: v.path,
        skipCompositedTextOverlay: value,
      );
    });
  }

  // Widget _buildPreviewTextOverlays() {
  //   if (_textOverlays.isEmpty) return const SizedBox.shrink();
  //
  //   return LayoutBuilder(
  //     builder: (context, constraints) {
  //       final screenSize = MediaQuery.of(context).size;
  //       final safeScreenWidth = screenSize.width <= 0 ? 1.0 : screenSize.width;
  //       final safeScreenHeight =
  //           screenSize.height <= 0 ? 1.0 : screenSize.height;
  //
  //       return IgnorePointer(
  //         child: Stack(
  //           children: _textOverlays.map((item) {
  //             final left = (item.position.dx / safeScreenWidth) *
  //                 constraints.maxWidth;
  //             final top = (item.position.dy / safeScreenHeight) *
  //                 constraints.maxHeight;
  //             final fontSize = (item.fontSize / safeScreenWidth) *
  //                 constraints.maxWidth;
  //
  //             final text = Text(
  //               item.isUppercase ? item.text.toUpperCase() : item.text,
  //               textAlign: item.alignment,
  //               style: GoogleFonts.poppins(
  //                 color: item.color,
  //                 fontSize: fontSize.clamp(12.0, 72.0),
  //                 fontWeight: item.fontWeight,
  //                 fontStyle: item.fontStyle,
  //               ),
  //             );
  //
  //             return Positioned(
  //               left: left.clamp(0.0, constraints.maxWidth - 8),
  //               top: top.clamp(0.0, constraints.maxHeight - 8),
  //               child: item.hasBackground
  //                   ? Container(
  //                       padding: EdgeInsets.symmetric(
  //                         horizontal: 10.w,
  //                         vertical: 6.h,
  //                       ),
  //                       decoration: BoxDecoration(
  //                         color: item.backgroundColor ??
  //                             Colors.black.withOpacity(0.5),
  //                         borderRadius: BorderRadius.circular(12.r),
  //                       ),
  //                       child: text,
  //                     )
  //                   : text,
  //             );
  //           }).toList(),
  //         ),
  //       );
  //     },
  //   );
  // }

  // Widget _buildPreviewTextOverlays({
  //   required double previewWidth,
  //   required double previewHeight,
  // }) {
  //   return Stack(
  //     children: _textOverlays.map((overlay) {
  //
  //       final originalWidth =
  //           overlay.originalCanvasSize?.width ??
  //               previewWidth;
  //
  //       final originalHeight =
  //           overlay.originalCanvasSize?.height ??
  //               previewHeight;
  //
  //       final widthRatio =
  //           previewWidth / originalWidth;
  //
  //       final heightRatio =
  //           previewHeight / originalHeight;
  //
  //       return Positioned(
  //         left: overlay.position.dx * widthRatio,
  //         top: overlay.position.dy * heightRatio,
  //
  //         child: IgnorePointer(
  //           child: Text(
  //             overlay.text,
  //             style: GoogleFonts.poppins(
  //               color: overlay.color,
  //               fontSize: overlay.fontSize * widthRatio,
  //               fontWeight:
  //               overlay.fontWeight ??
  //                   FontWeight.w600,
  //               fontStyle:
  //               overlay.fontStyle ??
  //                   FontStyle.normal,
  //             ),
  //           ),
  //         ),
  //       );
  //     }).toList(),
  //   );
  // }

  Widget _buildPreviewTextOverlays({
    required int mediaIndex,
    required Size containerSize,
    double? mediaAspectRatio,
    Size? videoPixelSize,
    bool mirrorHorizontal = false,
    BoxFit mediaFit = BoxFit.contain,
  }) {
    final fallbackSource = SocialTextOverlayItem.overlayCanvasSize(context);
    return SocialTextOverlayPreviewLayer(
      overlays: _textOverlaysForMediaIndex(mediaIndex),
      containerSize: containerSize,
      mediaAspectRatio: mediaAspectRatio,
      fallbackSourceSize: fallbackSource,
      videoPixelSize: videoPixelSize,
      mirrorHorizontal: mirrorHorizontal,
      mediaFit: mediaFit,
    );
  }

  Future<List<SocialTextOverlayItem>> _ensureOverlayNormalizationForVideos({
    List<SelectedVideo>? videos,
    List<SocialTextOverlayItem>? textOverlays,
    Size? screenSize,
    EdgeInsets? screenPadding,
  }) async {
    final workingVideos = videos ?? _videos;
    final workingOverlays = List<SocialTextOverlayItem>.from(
      textOverlays ?? _textOverlays,
    );
    if (workingOverlays.isEmpty || workingVideos.isEmpty) {
      return workingOverlays;
    }

    final localVideo = workingVideos.firstWhere(
      (v) => !v.path.startsWith('http'),
      orElse: () => workingVideos.first,
    );
    if (localVideo.path.startsWith('http')) return workingOverlays;

    final displaySize = await _resolveVideoDisplaySize(localVideo.path);
    final viewportSize = screenSize ?? MediaQuery.sizeOf(context);
    final padding = screenPadding ?? MediaQuery.paddingOf(context);
    final updated = <SocialTextOverlayItem>[];

    for (final overlay in workingOverlays) {
      // Always re-normalize against the real file dimensions so preview matches
      // the recorded clip (camera preview size can differ from encoded video).
      final fullTopLeft = Offset(
        overlay.position.dx,
        overlay.position.dy + padding.top,
      );
      final norm = SocialTextOverlayItem.normalizeTopLeftInCoverViewport(
        topLeftInViewport: fullTopLeft,
        viewportSize: viewportSize,
        contentSize: displaySize,
      );
      updated.add(
        overlay.copyWith(
          normalizedX: norm.dx,
          normalizedY: norm.dy,
          referenceMediaAspect: displaySize.width / displaySize.height,
        ),
      );
    }

    if (textOverlays == null && mounted) {
      setState(() => _textOverlays = updated);
    }
    return updated;
  }

  Future<List<SelectedVideo>> _prepareVideosWithTextOverlays({
    List<SelectedVideo>? videos,
    List<SocialTextOverlayItem>? textOverlays,
    Size? viewportSize,
    Size? screenSize,
    EdgeInsets? screenPadding,
  }) async {
    final workingVideos = List<SelectedVideo>.from(videos ?? _videos);
    var workingOverlays = await _ensureOverlayNormalizationForVideos(
      videos: workingVideos,
      textOverlays: textOverlays,
      screenSize: screenSize,
      screenPadding: screenPadding,
    );

    debugPrint('📹 _prepareVideosWithTextOverlays called:');
    debugPrint('  - Videos count: ${workingVideos.length}');
    debugPrint('  - Text overlays count: ${workingOverlays.length}');

    if (workingOverlays.isEmpty) {
      debugPrint('  ✅ No text overlays to render, returning original videos');
      return workingVideos;
    }

    if (workingVideos.isEmpty) {
      debugPrint('  ⚠️ No videos to process');
      return workingVideos;
    }

    final canvasSize =
        viewportSize ?? SocialTextOverlayItem.overlayCanvasSize(context);

    debugPrint('  📝 Text overlays:');
    for (var i = 0; i < workingOverlays.length; i++) {
      debugPrint(
        '    [$i] "${workingOverlays[i].text}" at (${workingOverlays[i].position.dx}, ${workingOverlays[i].position.dy})',
      );
    }

    final processed = <SelectedVideo>[];
    for (var i = 0; i < workingVideos.length; i++) {
      final video = workingVideos[i];
      debugPrint('  \n  🎥 Processing video [$i]: ${video.path}');

      if (video.path.startsWith('http')) {
        debugPrint('    ⚠️ Remote video (HTTP), skipping overlay rendering');
        processed.add(video);
        continue;
      }

      if (video.shouldSkipAppTextOverlay) {
        debugPrint(
          '    ✅ Skipping extra overlay compositing (baked path or user opt-out)',
        );
        processed.add(video);
        continue;
      }

      debugPrint(
        '    🎬 Rendering ${workingOverlays.length} text overlays onto video...',
      );
      final bakedPath = await _renderTextOverlaysOnVideo(
        video.path,
        textOverlays: workingOverlays,
        viewportSize: canvasSize,
      );

      if (bakedPath != video.path) {
        debugPrint('    ✅ Overlay rendering completed, new path: $bakedPath');
      } else {
        debugPrint(
          '    ⚠️ Overlay rendering returned original path (might have failed)',
        );
      }

      processed.add(
        SelectedVideo(
          id: video.id,
          path: bakedPath,
          skipCompositedTextOverlay:
              bakedPath.contains('video_overlay_') ||
              video.skipCompositedTextOverlay,
        ),
      );
    }

    debugPrint('\n📹 _prepareVideosWithTextOverlays finished:');
    debugPrint('  - Processed ${processed.length} videos');
    return processed;
  }

  /// Display-oriented size (matches feed / VideoPlayer), not raw stream metadata.
  Future<Size> _resolveVideoDisplaySize(String videoPath) async {
    VideoPlayerController? controller;
    try {
      controller = VideoPlayerController.file(File(videoPath));
      await controller.initialize();
      final size = controller.value.size;
      if (size.width > 0 && size.height > 0) {
        return size;
      }
    } catch (e) {
      debugPrint('VideoPlayer size probe failed: $e');
    } finally {
      await controller?.dispose();
    }

    try {
      final probeSession = await FFprobeKit.getMediaInformation(videoPath);
      final info = await probeSession.getMediaInformation();
      if (info != null) {
        for (final stream in info.getStreams()) {
          final w = stream.getWidth();
          final h = stream.getHeight();
          if (w != null && h != null && w > 0 && h > 0) {
            return Size(w.toDouble(), h.toDouble());
          }
        }
      }
    } catch (e) {
      debugPrint('FFprobe size probe failed: $e');
    }

    return SocialTextOverlayItem.overlayCanvasSize(context);
  }

  Future<String> _renderTextOverlaysOnVideo(
    String videoPath, {
    List<SocialTextOverlayItem>? textOverlays,
    Size? viewportSize,
  }) async {
    try {
      final overlays = textOverlays ?? _textOverlays;
      if (overlays.isEmpty) return videoPath;

      final inputFile = File(videoPath);
      if (!await inputFile.exists()) {
        debugPrint('Video file does not exist: $videoPath');
        return videoPath;
      }

      final displaySize = await _resolveVideoDisplaySize(videoPath);
      final videoWidth = displaySize.width.round();
      final videoHeight = displaySize.height.round();
      final canvasSize =
          viewportSize ?? SocialTextOverlayItem.overlayCanvasSize(context);

      debugPrint(
        '🎬 Rendering ${overlays.length} overlays on video (${videoWidth}x$videoHeight)...',
      );

      // Use writable temp directory — gallery/recorded paths may be read-only
      final tempDir = await getTemporaryDirectory();

      // Render overlays to a transparent PNG using Flutter dart:ui
      final pngPath = await _renderOverlaysToPng(
        overlays,
        videoWidth,
        videoHeight,
        canvasSize,
        tempDir.path,
        mirrorHorizontal: SocialTextOverlayItem.isHorizontallyFlippedVideoPath(
          videoPath,
        ),
      );

      if (pngPath == null) {
        debugPrint('❌ Failed to render overlay PNG, returning original video');
        return videoPath;
      }

      final outputPath =
          '${tempDir.path}/video_overlay_${DateTime.now().millisecondsSinceEpoch}.mp4';

      debugPrint('Input: $videoPath');
      debugPrint('Output: $outputPath');

      // Static PNG is a single frame; without -loop 1 the overlay stream ends
      // immediately and disappears after the first decoded frame during playback.
      final args = <String>[
        '-y',
        '-i', videoPath,
        '-loop', '1', '-i', pngPath,
        '-filter_complex',
        '[0:v]scale=$videoWidth:$videoHeight:force_original_aspect_ratio=decrease,'
            'pad=$videoWidth:$videoHeight:(ow-iw)/2:(oh-ih)/2[base];'
            '[base][1:v]overlay=0:0:shortest=1',
        '-map', '0:a?',
        '-c:v', 'libx264',
        '-preset', 'ultrafast',
        '-crf', '23',
        '-pix_fmt', 'yuv420p',
        // AMR-NB and some camera codecs cannot be muxed into MP4 with -c:a copy.
        '-c:a', 'aac',
        '-b:a', '128k',
        outputPath,
      ];

      final session = await FFmpegKit.executeWithArguments(args);
      final returnCode = await session.getReturnCode();
      final logs = await session.getOutput();

      // Clean up temp overlay PNG
      try {
        await File(pngPath).delete();
      } catch (_) {}

      debugPrint('FFmpeg return code: $returnCode');

      if (ReturnCode.isSuccess(returnCode)) {
        final outputFile = File(outputPath);
        if (await outputFile.exists()) {
          debugPrint('✅ Video overlay rendering successful');
          return outputPath;
        } else {
          debugPrint('❌ Output file not created');
          debugPrint('FFmpeg logs: $logs');
        }
      } else {
        debugPrint('❌ FFmpeg failed with return code: $returnCode');
        debugPrint('FFmpeg logs: $logs');
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Failed to render text overlay on video: $e');
      debugPrint('Stack trace: $stackTrace');
    }
    return videoPath;
  }

  /// Renders [overlays] onto a transparent PNG at [videoWidth]x[videoHeight]
  /// using Flutter's dart:ui engine. Returns the PNG file path, or null on failure.
  Future<String?> _renderOverlaysToPng(
    List<SocialTextOverlayItem> overlays,
    int videoWidth,
    int videoHeight,
    Size viewportSize,
    String outputDir, {
    bool mirrorHorizontal = false,
  }) async {
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);

      final videoSize = Size(videoWidth.toDouble(), videoHeight.toDouble());

      for (final overlay in overlays) {
        final text = overlay.isUppercase
            ? overlay.text.toUpperCase()
            : overlay.text;
        if (text.isEmpty) continue;

        final sourceCanvas = overlay.originalCanvasSize ?? viewportSize;
        final scaledFontSize =
            (overlay.fontSize.sp * (videoSize.width / sourceCanvas.width))
                .clamp(10.0, 400.0);

        final textPainter = TextPainter(
          text: TextSpan(
            text: text,
            style: overlay.googleTextStyle(scaledFontSize),
          ),
          textAlign: overlay.alignment,
          textDirection: TextDirection.ltr,
        );
        textPainter.layout(
          maxWidth: SocialTextOverlayItem.overlayMaxTextWidth(videoSize),
        );

        var mapped = overlay.resolveVideoPixelPosition(videoSize);

        if (mirrorHorizontal) {
          mapped = Offset(
            videoSize.width - mapped.dx - textPainter.width,
            mapped.dy,
          );
        }

        if (overlay.hasBackground) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                mapped.dx - 10,
                mapped.dy - 6,
                textPainter.width + 20,
                textPainter.height + 12,
              ),
              const Radius.circular(12),
            ),
            Paint()
              ..color =
                  overlay.backgroundColor ?? Colors.black.withOpacity(0.5),
          );
        }

        textPainter.paint(canvas, mapped);
      }

      final picture = recorder.endRecording();
      final image = await picture.toImage(videoWidth, videoHeight);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (byteData == null) return null;

      final pngPath =
          '$outputDir/overlay_${DateTime.now().millisecondsSinceEpoch}.png';
      await File(pngPath).writeAsBytes(byteData.buffer.asUint8List());
      return pngPath;
    } catch (e) {
      debugPrint('Error rendering overlay PNG: $e');
      return null;
    }
  }

  Widget _buildMainPreviewContent() {
    // if (widget.audioPath != null && widget.audioPath!.isNotEmpty) {
    //   return CreatePostAudioPreview(
    //     audioPath: widget.audioPath!,
    //     audioBgHex: widget.audioBg,
    //   );
    // }

    if (_isAudioPost) {
      return Stack(
        children: [
          Positioned.fill(
            child: CreatePostAudioPreview(
              audioPath: widget.audioPath!,
              audioBgHex: widget.audioBg,
            ),
          ),
          if (_textOverlaysForMediaIndex(0).isNotEmpty)
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return _buildPreviewTextOverlays(
                    mediaIndex: 0,
                    containerSize: Size(
                      constraints.maxWidth,
                      constraints.maxHeight,
                    ),
                    mediaAspectRatio: 9 / 16,
                  );
                },
              ),
            ),

          /// 🔥 SAME RIGHT SIDE ICONS (COPY SAME DESIGN)
          Positioned(
            right: 8.w,
            top: 2.h,
            child: Column(
              children: [
                /// 🎵 MUSIC ICON
                GestureDetector(
                  onTap: () async {
                    final song = await AddSongBottomSheet.show(context);
                    if (song != null) {
                      setState(() => _selectedSong = song);
                    }
                  },
                  child: Container(
                    width: 50.w,
                    height: 50.w,
                    margin: EdgeInsets.only(bottom: 12.h),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        _musicIconPath,
                        width: 24.w,
                        height: 24.h,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ),

                /// ⚡ FLASH ICON
                GestureDetector(
                  onTap: () async {
                    final selected = await EffectsBottomSheet.show(context);
                    if (selected != null) {
                      setState(
                        () => _selectedEffect = selected.id == 'none'
                            ? null
                            : selected,
                      );
                    }
                  },
                  child: Container(
                    width: 50.w,
                    height: 50.w,
                    margin: EdgeInsets.only(bottom: 12.h),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        _flashIconPath,
                        width: 24.w,
                        height: 24.h,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ),

                /// 🔤 TEXT ICON
                GestureDetector(
                  onTap: _onTextTap,
                  child: Container(
                    width: 50.w,
                    height: 50.w,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        _textIconPath,
                        width: 24.w,
                        height: 24.h,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 8.w,
            top: 6.h,
            child: Column(
              children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 41.w,
                    height: 41.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(1000.r),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        'assets/icons/social/add_image_close.svg',
                        width: 24.w,
                        height: 24.h,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                        errorBuilder: (context, error, stackTrace) =>
                            Icon(Icons.close, color: Colors.white, size: 24.w),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
    final total = _videos.length + _images.length;
    if (total == 0) {
      return Center(
        child: Icon(
          Icons.add_photo_alternate_outlined,
          size: 64.w,
          color: Colors.white38,
        ),
      );
    }

    final index = _selectedMediaIndex.clamp(0, total - 1);

    Widget mediaWidget;

    if (index < _videos.length) {
      final video = _videos[index];

      final isCurrentVideo =
          _previewVideoPath == video.path &&
          _previewVideoController != null &&
          _previewVideoController!.value.isInitialized;

      if (isCurrentVideo) {
        final videoSize = _previewVideoController!.value.size;
        mediaWidget = SizedBox.expand(
          child: ClipRect(
            child: FittedBox(
              fit: BoxFit.cover,
              alignment: Alignment.center,
              child: SizedBox(
                width: videoSize.width > 0 ? videoSize.width : 1,
                height: videoSize.height > 0 ? videoSize.height : 1,
                child: VideoPlayer(_previewVideoController!),
              ),
            ),
          ),
        );
      } else {
        mediaWidget = Center(
          child: SizedBox(
            width: 32.w,
            height: 32.w,
            child: ThemedLoader(strokeWidth: 2),
          ),
        );
      }
    } else {
      final imageIndex = index - _videos.length;
      final image = _images[imageIndex];
      final path = image.path;

      mediaWidget = SizedBox.expand(
        child: path.startsWith('assets/')
            ? Image.asset(path, fit: BoxFit.cover)
            : path.startsWith('http')
            ? Image.network(path, fit: BoxFit.cover)
            : Image.file(File(path), fit: BoxFit.cover),
      );
    }

    /// 🔥 FINAL STACK WITH RIGHT SIDE ICONS
    return Stack(
      children: [
        Positioned.fill(child: mediaWidget),
        if (_textOverlaysForMediaIndex(index).isNotEmpty &&
            (index >= _videos.length ||
                !_videos[index].shouldSkipAppTextOverlay))
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isVideo = index < _videos.length;
                final controller = _previewVideoController;
                final initialized =
                    controller != null && controller.value.isInitialized;
                final aspectRatio = isVideo && initialized
                    ? controller.value.aspectRatio
                    : null;
                final videoPixels = isVideo && initialized
                    ? controller.value.size
                    : null;
                final mirror =
                    isVideo &&
                    index < _videos.length &&
                    SocialTextOverlayItem.isHorizontallyFlippedVideoPath(
                      _videos[index].path,
                    );
                return _buildPreviewTextOverlays(
                  mediaIndex: index,
                  containerSize: Size(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  ),
                  mediaAspectRatio: aspectRatio,
                  videoPixelSize: videoPixels,
                  mirrorHorizontal: mirror,
                  mediaFit: isVideo ? BoxFit.cover : BoxFit.contain,
                );
              },
            ),
          ),

        /// RIGHT SIDE ICONS (VERTICAL)
        if (!(_selectedEffect?.id == 'vote' ||
            widget.postMode == SocialPostMode.vote))
          // Positioned(
          //   right: 12.w,
          //   top: 12.h,
          //   child: Column(
          //     children: [
          //       /// EFFECT ICON
          //       GestureDetector(
          //         onTap: () async {
          //           final selected = await EffectsBottomSheet.show(context);
          //           if (selected != null) {
          //             setState(() => _selectedEffect =
          //             selected.id == 'none' ? null : selected);
          //           }
          //         },
          //         child: Container(
          //           width: 50.w,
          //           height: 50.w,
          //           margin: EdgeInsets.only(bottom: 12.h),
          //           decoration: BoxDecoration(
          //             color: Colors.black.withOpacity(0.4),
          //             borderRadius: BorderRadius.circular(14.r),
          //           ),
          //           child: Center(
          //             child: Icon(
          //               Icons.auto_awesome,
          //               color: Colors.white,
          //               size: 24.w,
          //             ),
          //           ),
          //         ),
          //       ),
          //
          //       /// MUSIC ICON
          //       GestureDetector(
          //         onTap: () async {
          //           final song = await AddSongBottomSheet.show(context);
          //           if (song != null) {
          //             setState(() => _selectedSong = song);
          //           }
          //         },
          //         child: Container(
          //           width: 50.w,
          //           height: 50.w,
          //           decoration: BoxDecoration(
          //             color: Colors.black.withOpacity(0.4),
          //             borderRadius: BorderRadius.circular(14.r),
          //           ),
          //           child: Center(
          //             child: Icon(
          //               Icons.music_note,
          //               color: Colors.white,
          //               size: 24.w,
          //             ),
          //           ),
          //         ),
          //       ),
          //       SizedBox(height: 7,),
          //       GestureDetector(
          //         // onTap: _onTextOverlayTap,
          //         // onTap: () async {
          //         //   final items = _allMedia;
          //         //
          //         //   if (items.isEmpty) return;
          //         //
          //         //   final index = _currentIndex.clamp(0, items.length - 1);
          //         //   final item = items[index];
          //         //
          //         //   if (item.isVideo) {
          //         //     AppSnackbar.showError(
          //         //       'Text overlay is only available for photos.',
          //         //       context: context,
          //         //     );
          //         //     return;
          //         //   }
          //         //
          //         //   final result = await Navigator.push(
          //         //     context,
          //         //     MaterialPageRoute(
          //         //       builder: (_) => InstaTextEditor(
          //         //         image: item.path, // ✅ REAL IMAGE PATH
          //         //       ),
          //         //     ),
          //         //   );
          //         //
          //         //   if (result != null) {
          //         //     setState(() {
          //         //       _overlayPerIndex[index] = result;
          //         //     });
          //         //   }
          //         // },
          //         child: Container(
          //           // width: 40.w,
          //           // height: 40.w,
          //           // decoration: BoxDecoration(
          //           //   color: Colors.black.withOpacity(0.4),
          //           //   // shape: BoxShape.circle,
          //           // ),
          //           width: 50.w,
          //           height: 50.w,
          //           decoration: BoxDecoration(
          //             color: Colors.black.withOpacity(0.4),
          //             borderRadius: BorderRadius.circular(14.r),
          //           ),
          //
          //           alignment: Alignment.center,
          //           child: Text(
          //             'Aa',
          //             style: GoogleFonts.poppins(
          //               color: Colors.white,
          //               fontSize: 18.sp,
          //               fontWeight: FontWeight.w600,
          //             ),
          //           ),
          //         ),
          //       ),
          //     ],
          //   ),
          // ),
          Positioned(
            right: 8.w,
            top: 2.h,
            child: Column(
              children: [
                /// 🎵 MUSIC ICON (NEW - TOP)
                GestureDetector(
                  onTap: () async {
                    final song = await AddSongBottomSheet.show(context);
                    if (song != null) {
                      setState(() => _selectedSong = song);
                    }
                  },
                  child: Container(
                    width: 50.w,
                    height: 50.w,
                    margin: EdgeInsets.only(bottom: 12.h),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        _musicIconPath,
                        width: 24.w,
                        height: 24.h,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ),

                /// FLASH ICON
                GestureDetector(
                  onTap: () async {
                    final selected = await EffectsBottomSheet.show(context);
                    if (selected != null) {
                      setState(
                        () => _selectedEffect = selected.id == 'none'
                            ? null
                            : selected,
                      );
                    }
                  },
                  child: Container(
                    width: 50.w,
                    height: 50.w,
                    margin: EdgeInsets.only(bottom: 12.h),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        _flashIconPath,
                        width: 24.w,
                        height: 24.h,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ),

                /// TEXT ICON TEXT ON POST
                GestureDetector(
                  onTap: _onTextTap,
                  // onTap: _onTextOverlayTap,
                  child: Container(
                    width: 50.w,
                    height: 50.w,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        _textIconPath,
                        width: 24.w,
                        height: 24.h,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        Positioned(
          left: 8.w,
          top: 1.h,
          child: Column(
            children: [
              GestureDetector(
                onTap: () => context.pop(),
                child: Container(
                  width: 41.w,
                  height: 41.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(1000.r),
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/icons/social/add_image_close.svg',
                      width: 24.w,
                      height: 24.h,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                      errorBuilder: (context, error, stackTrace) =>
                          Icon(Icons.close, color: Colors.white, size: 24.w),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _addMoreImages() async {
    if (_images.length + _videos.length >= 5) {
      AppSnackbar.showError('Maximum 5 media items allowed.', context: context);
      return;
    }
    final result = await AddImageBottomSheet.show(
      context,
      shouldNavigate: false,
    );
    if (result != null) {
      setState(() {
        int remaining = 5 - (_images.length + _videos.length);
        if (result is List<SelectedImage>) {
          _images.addAll(result.take(remaining));
        } else if (result is Map<String, dynamic>) {
          final newImages = result['images'] as List<SelectedImage>? ?? [];
          final newVideos = result['videos'] as List<SelectedVideo>? ?? [];
          if (newVideos.isNotEmpty && remaining > 0) {
            final take = newVideos.take(remaining).toList();
            _videos.addAll(take);
            remaining -= take.length;
          }
          if (newImages.isNotEmpty && remaining > 0) {
            _images.addAll(newImages.take(remaining));
          }
        }
      });

      // If images were added to a pure video post, it is no longer a pure
      // video-only post, so music can be added again (no automatic changes)
    }
  }

  void _removeMusic() => setState(() => _selectedSong = null);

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
        // Add Location
        // GestureDetector(
        //   onTap: _pickLocation,
        //   child: Container(
        //     padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        //     decoration: BoxDecoration(
        //       color: const Color(0xFF2A2A2A),
        //       borderRadius: BorderRadius.circular(14.r),
        //     ),
        //     child: Row(
        //       children: [
        //         Icon(Icons.location_on_outlined, color: Colors.white70, size: 20.w),
        //         SizedBox(width: 10.w),
        //         Expanded(
        //           child: Text(
        //             _location ?? 'Add Location',
        //             style: AppTypography.bodyMedium.copyWith(
        //               color: _location != null ? Colors.white : const Color(0xFFA4A4A4),
        //               fontSize: 13.sp,
        //             ),
        //             overflow: TextOverflow.ellipsis,
        //           ),
        //         ),
        //       ],
        //     ),
        //   ),
        // ),
        if (_location != null) ...[
          // Full width when selected so long addresses ellipsize instead of overflowing
          GestureDetector(
            onTap: _pickLocation,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    color: const Color(0xFFB388FF),
                    size: 18.w,
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: Text(
                      LocationAddressFormatter.formatForDisplay(_location!),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: const Color(0xFFBDBDBD),
                        fontSize: 11.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 10.h),
        ],
        Wrap(
          spacing: 10.w,
          runSpacing: 5.h,
          children: [
            if (_location == null)
              _buildActionChip(
                icon: Icons.location_on_outlined,
                label: 'Location',
                onTap: _pickLocation,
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
        SizedBox(height: 16.h),
        // // Add a catchy title
        // Text(
        //   'Add a catchy title',
        //   style: AppTypography.bodySmall.copyWith(
        //     color: const Color(0xFFA4A4A4),
        //     fontSize: 12.sp,
        //   ),
        // ),
        // SizedBox(height: 6.h),
        // Container(
        //   height: 48.h,
        //   padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        //   decoration: BoxDecoration(
        //     color: const Color(0xFF2A2A2A),
        //     borderRadius: BorderRadius.circular(14.r),
        //   ),
        //   child: TextField(
        //     controller: _titleController,
        //     maxLength: 50,
        //     inputFormatters: [
        //       LengthLimitingTextInputFormatter(50),
        //     ],
        //     onChanged: (value) {
        //       if (value.length > 50) {
        //         setState(() => _titleError = "Max 50 characters allowed");
        //       } else {
        //         setState(() => _titleError = null);
        //       }
        //     },
        //     style: AppTypography.bodyMedium.copyWith(
        //       color: Colors.white,
        //       fontSize: 13.sp,
        //     ),
        //     decoration: const InputDecoration(
        //       hintText: 'enter your title',
        //       hintStyle: TextStyle(color: Color(0xFFA4A4A4)),
        //       border: InputBorder.none,
        //       enabledBorder: InputBorder.none,
        //       focusedBorder: InputBorder.none,
        //       errorBorder: InputBorder.none,
        //       focusedErrorBorder: InputBorder.none,
        //       disabledBorder: InputBorder.none,
        //       contentPadding: EdgeInsets.zero,
        //       isDense: true,
        //       counterStyle: TextStyle(
        //         color: Colors.white, // ✅ WHITE COUNTER
        //         fontSize: 11,
        //       ),
        //     ),
        //   ),
        // ),
        // if (_titleError != null)
        //   Padding(
        //     padding: EdgeInsets.only(top: 4.h, left: 4.w),
        //     child: Text(
        //       _titleError!,
        //       style: TextStyle(color: Colors.red, fontSize: 11.sp),
        //     ),
        //   ),
        // SizedBox(height: 16.h),
        // Add caption
        // Add a catchy title
        Text(
          'Add a catchy title',
          style: AppTypography.bodySmall.copyWith(
            color: const Color(0xFFA4A4A4),
            fontSize: 12.sp,
          ),
        ),
        SizedBox(height: 6.h),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 48.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: TextField(
                controller: _titleController,
                maxLength: 50,
                maxLines: null, // ✅ multiline enable
                keyboardType: TextInputType.multiline,
                inputFormatters: [LengthLimitingTextInputFormatter(50)],
                onChanged: (value) {
                  if (value.length > 50) {
                    setState(() => _titleError = "Max 50 characters allowed");
                  } else if (_titleError != null) {
                    setState(() => _titleError = null);
                  } else {
                    setState(() {});
                  }
                },
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white,
                  fontSize: 13.sp,
                ),
                decoration: const InputDecoration(
                  hintText: 'enter your title',
                  hintStyle: TextStyle(color: Color(0xFFA4A4A4)),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,

                  counterText: "", // remove default counter
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
              ),
            ),

            // ✅ Counter + validation on same line
            Padding(
              padding: EdgeInsets.only(top: 4.h, left: 4.w, right: 6.w),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_titleError != null)
                    Expanded(
                      child: Text(
                        _titleError!,
                        style: TextStyle(color: Colors.red, fontSize: 11.sp),
                      ),
                    )
                  else
                    const Spacer(),
                  Text(
                    "${_titleController.text.length}/50",
                    style: TextStyle(color: Colors.white, fontSize: 11.sp),
                  ),
                ],
              ),
            ),
          ],
        ),

        // SizedBox(height: 8.h),
        //   Text(
        //     'Add caption',
        //     style: AppTypography.bodySmall.copyWith(
        //       color: const Color(0xFFA4A4A4),
        //       fontSize: 12.sp,
        //     ),
        //   ),
        // SizedBox(height: 6.h),
        // Container(
        //   height: 132.h,
        //   padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        //   decoration: BoxDecoration(
        //     color: const Color(0xFF2A2A2A),
        //     borderRadius: BorderRadius.circular(14.r),
        //   ),
        //   child: TextField(
        //     controller: _captionController,
        //     maxLength: 200,
        //     inputFormatters: [
        //       LengthLimitingTextInputFormatter(200),
        //     ],
        //     onChanged: (value) {
        //       if (value.length > 200) {
        //         setState(() => _captionError = "Max 200 characters allowed");
        //       } else {
        //         setState(() => _captionError = null);
        //       }
        //     },
        //
        //     maxLines: null,
        //     style: AppTypography.bodyMedium.copyWith(
        //       color: const Color(0xFFA4A4A4),
        //       fontSize: 13.sp,
        //     ),
        //     decoration: const InputDecoration(
        //       hintText: 'enter your caption',
        //       hintStyle: TextStyle(color: Color(0xFFA4A4A4)),
        //       border: InputBorder.none,
        //       enabledBorder: InputBorder.none,
        //       focusedBorder: InputBorder.none,
        //       errorBorder: InputBorder.none,
        //       focusedErrorBorder: InputBorder.none,
        //       disabledBorder: InputBorder.none,
        //       contentPadding: EdgeInsets.zero,
        //       isDense: true,
        //       counterStyle: TextStyle(
        //         color: Colors.white, // ✅ WHITE COUNTER
        //         fontSize: 11,
        //       ),
        //     ),
        //   ),
        // ),
        // if (_captionError != null)
        //   Padding(
        //     padding: EdgeInsets.only(top: 4.h, left: 4.w),
        //     child: Text(
        //       _captionError!,
        //       style: TextStyle(color: Colors.red, fontSize: 11.sp),
        //     ),
        //   ),
        // Add caption
        Text(
          'Add caption',
          style: AppTypography.bodySmall.copyWith(
            color: const Color(0xFFA4A4A4),
            fontSize: 12.sp,
          ),
        ),
        SizedBox(height: 6.h),

        // Column(
        //   crossAxisAlignment: CrossAxisAlignment.start,
        //   children: [
        //     // Container(
        //     //   height: 112.h,
        //     //   padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        //     //   decoration: BoxDecoration(
        //     //     color: const Color(0xFF2A2A2A),
        //     //     borderRadius: BorderRadius.circular(14.r),
        //     //   ),
        //     //   child: TextField(
        //     //     controller: _captionController,
        //     //     maxLength: 200,
        //     //     maxLines: null,
        //     //     keyboardType: TextInputType.multiline,
        //     //     inputFormatters: [
        //     //       LengthLimitingTextInputFormatter(200),
        //     //     ],
        //     //     onChanged: (value) {
        //     //       if (value.length > 200) {
        //     //         setState(() => _captionError = "Max 200 characters allowed");
        //     //       } else {
        //     //         setState(() => _captionError = null);
        //     //       }
        //     //     },
        //     //     style: AppTypography.bodyMedium.copyWith(
        //     //       color: const Color(0xFFA4A4A4),
        //     //       fontSize: 13.sp,
        //     //     ),
        //     //     decoration: const InputDecoration(
        //     //       hintText: 'enter your caption',
        //     //       hintStyle: TextStyle(color: Color(0xFFA4A4A4)),
        //     //
        //     //       border: InputBorder.none,
        //     //       enabledBorder: InputBorder.none,
        //     //       focusedBorder: InputBorder.none,
        //     //       errorBorder: InputBorder.none,
        //     //       focusedErrorBorder: InputBorder.none,
        //     //       disabledBorder: InputBorder.none,
        //     //
        //     //       counterText: "", // remove default counter
        //     //       contentPadding: EdgeInsets.zero,
        //     //       isDense: true,
        //     //     ),
        //     //   ),
        //     // ),
        //
        //     // ✅ Custom counter
        //     CompositedTransformTarget(
        //       link: _layerLink,
        //       child: TextField(
        //         controller: _captionController,
        //         maxLines: null,
        //         style: TextStyle(color: Colors.white),
        //         onChanged: (value) {
        //           _handleHashtagDetection(value);
        //           setState(() {});
        //         },
        //         decoration: InputDecoration(
        //           hintText: "enter your caption",
        //           hintStyle: TextStyle(color: Color(0xFFA4A4A4)),
        //           border: InputBorder.none,
        //         ),
        //       ),
        //     ),
        //     Padding(
        //       padding: EdgeInsets.only(top: 4.h, right: 6.w),
        //       child: Align(
        //         alignment: Alignment.centerRight,
        //         child: Text(
        //           "${_captionController.text.length}/200",
        //           style: TextStyle(color: Colors.white, fontSize: 11.sp),
        //         ),
        //       ),
        //     ),
        //
        //     if (_captionError != null)
        //       Padding(
        //         padding: EdgeInsets.only(top: 4.h, left: 4.w),
        //         child: Text(
        //           _captionError!,
        //           style: TextStyle(color: Colors.red, fontSize: 11.sp),
        //         ),
        //       ),
        //   ],
        // ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 112.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: CompositedTransformTarget(
                link: _layerLink,
                child: TextField(
                  controller: _captionController,
                  maxLength: 200,
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  style: TextStyle(color: Colors.white),
                  onChanged: (value) {
                    _handleHashtagDetection(value);
                    final shouldClearTitleError =
                        _titleError != null &&
                        _titleError!.contains('caption or description');
                    if ((_captionError != null && value.trim().isNotEmpty) ||
                        shouldClearTitleError) {
                      setState(() {
                        if (_captionError != null && value.trim().isNotEmpty) {
                          _captionError = null;
                        }
                        if (shouldClearTitleError) {
                          _titleError = null;
                        }
                      });
                    } else {
                      setState(() {});
                    }
                  },
                  decoration: const InputDecoration(
                    hintText: 'enter your caption',
                    hintStyle: TextStyle(color: Color(0xFFA4A4A4)),
                    border: InputBorder.none,
                    counterText: "",
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                  ),
                ),
              ),
            ),

            /// counter
            Padding(
              padding: EdgeInsets.only(top: 4.h, right: 6.w),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "${_captionController.text.length}/200",
                  style: TextStyle(color: Colors.white, fontSize: 11.sp),
                ),
              ),
            ),
            if (_captionError != null)
              Padding(
                padding: EdgeInsets.only(top: 4.h, left: 4.w),
                child: Text(
                  _captionError!,
                  style: TextStyle(color: Colors.red, fontSize: 11.sp),
                ),
              ),
          ],
        ),
        if (_links.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _links.map((link) {
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF9D4EDD)],
                  ),
                  borderRadius: BorderRadius.circular(20),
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
        // SizedBox(height: 16.h),
        // // #AddHashtag
        // Container(
        //   height: 48.h,
        //   padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        //   decoration: BoxDecoration(
        //     color: const Color(0xFF2A2A2A),
        //     borderRadius: BorderRadius.circular(14.r),
        //   ),
        //   child: Row(
        //     children: [
        //       Expanded(
        //         child: TextField(
        //           controller: _hashtagController,
        //           style: AppTypography.bodyMedium.copyWith(
        //             color: const Color(0xFF4FC3F7),
        //             fontSize: 13.sp,
        //           ),
        //           decoration: const InputDecoration(
        //             hintText: '#AddHashtag',
        //             hintStyle: TextStyle(color: Color(0xFFA4A4A4)),
        //             border: InputBorder.none,
        //             enabledBorder: InputBorder.none,
        //             focusedBorder: InputBorder.none,
        //             errorBorder: InputBorder.none,
        //             focusedErrorBorder: InputBorder.none,
        //             disabledBorder: InputBorder.none,
        //             contentPadding: EdgeInsets.zero,
        //             isDense: true,
        //           ),
        //         ),
        //       ),
        //       SvgPicture.asset(
        //         'assets/icons/social/hashtag_icon.svg',
        //         width: 24.w,
        //         height: 24.h,
        //         colorFilter: const ColorFilter.mode(Color(0xFF4FC3F7), BlendMode.srcIn),
        //         errorBuilder: (_, __, ___) => Icon(Icons.tag, color: const Color(0xFF4FC3F7), size: 24.w),
        //       ),
        //     ],
        //   ),
        // ),
        // SizedBox(height: 16.h),
        // // Mention (tagged friends - tappable)
        // GestureDetector(
        //   onTap: () => _showTagFriendsBottomSheet(context),
        //   child: Container(
        //     height: 48.h,
        //     padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        //     decoration: BoxDecoration(
        //       color: const Color(0xFF2A2A2A),
        //       borderRadius: BorderRadius.circular(14.r),
        //     ),
        //     child: Row(
        //       children: [
        //         Expanded(
        //           child: Text(
        //             _taggedFriends.isEmpty ? 'Mention' : _taggedFriends.map((f) => f.fullName).join(', '),
        //             style: AppTypography.bodyMedium.copyWith(
        //               color: _taggedFriends.isEmpty ? const Color(0xFFA4A4A4) : Colors.white,
        //               fontSize: 13.sp,
        //             ),
        //           ),
        //         ),
        //         Icon(Icons.alternate_email, color: const Color(0xFF4FC3F7), size: 24.w),
        //       ],
        //     ),
        //   ),
        // ),
        // SizedBox(height: 16.h),
        // // Add link
        // Container(
        //   height: 48.h,
        //   padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        //   decoration: BoxDecoration(
        //     color: const Color(0xFF2A2A2A),
        //     borderRadius: BorderRadius.circular(14.r),
        //   ),
        //   child: Row(
        //     children: [
        //       Expanded(
        //         child: TextField(
        //           controller: _linkController,
        //           style: AppTypography.bodyMedium.copyWith(
        //             color: Colors.white,
        //             fontSize: 13.sp,
        //           ),
        //           decoration: const InputDecoration(
        //             hintText: 'Add link',
        //             hintStyle: TextStyle(color: Color(0xFFA4A4A4)),
        //             border: InputBorder.none,
        //             enabledBorder: InputBorder.none,
        //             focusedBorder: InputBorder.none,
        //             errorBorder: InputBorder.none,
        //             focusedErrorBorder: InputBorder.none,
        //             disabledBorder: InputBorder.none,
        //             contentPadding: EdgeInsets.zero,
        //             isDense: true,
        //           ),
        //         ),
        //       ),
        //       Icon(Icons.link, color: const Color(0xFF4FC3F7), size: 24.w),
        //     ],
        //   ),
        // ),
        SizedBox(height: 6.h),

        GestureDetector(
          onTap: _openBusinessSheet,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(14.r),
            ),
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
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.white, size: 20.sp),
              ],
            ),
          ),
        ),
        SizedBox(height: 12.h),
        // SizedBox(height: 16.h),
        // Everyone can view this post (privacy)
        GestureDetector(
          onTap: () async {
            final result = await PostPrivacyBottomSheet.show(
              context,
              initial: _postVisibility,
            );
            if (result != null && mounted) {
              setState(() {
                _postVisibility = result;
                _visibility = result == PostVisibility.everyone
                    ? 'Everyone can view this post'
                    : result == PostVisibility.friends
                    ? 'Friends can view this post'
                    : 'Only you can view this post';
              });
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _visibility,
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white,
                      fontSize: 13.sp,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.white54, size: 24.w),
              ],
            ),
          ),
        ),
        SizedBox(height: 12.h),
        // More options
        GestureDetector(
          onTap: () async {
            final result = await PostMoreOptionsBottomSheet.show(
              context,
              initial: _moreOptions,
            );
            if (result != null && mounted) {
              setState(() => _moreOptions = result);
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Row(
              children: [
                Text(
                  'More options',
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 13.sp,
                  ),
                ),
                const Spacer(),
                Icon(Icons.chevron_right, color: Colors.white54, size: 24.w),
              ],
            ),
          ),
        ),
        SizedBox(height: 12.h),
        // Cross-posting
        // GestureDetector(
        //   onTap: () async {
        //     final result = await CrossPostingBottomSheet.show(
        //       context,
        //       initialSelected: _crossPostPlatforms,
        //     );
        //     if (result != null && mounted) {
        //       setState(() => _crossPostPlatforms = result);
        //     }
        //   },
        //   child: Container(
        //     padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        //     decoration: BoxDecoration(
        //       color: const Color(0xFF2A2A2A),
        //       borderRadius: BorderRadius.circular(14.r),
        //     ),
        //     child: Row(
        //       children: [
        //         Text(
        //           'Cross-posting',
        //           style: AppTypography.bodyMedium.copyWith(
        //             color: Colors.white,
        //             fontSize: 13.sp,
        //           ),
        //         ),
        //         // if (_crossPostPlatforms.isNotEmpty) ...[
        //         //   SizedBox(width: 8.w),
        //         //   Container(
        //         //     padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
        //         //     decoration: BoxDecoration(
        //         //       color: const Color(0xFFFF467E).withOpacity(0.2),
        //         //       borderRadius: BorderRadius.circular(8.r),
        //         //     ),
        //         //     child: Text(
        //         //       '${_crossPostPlatforms.length}',
        //         //       style: AppTypography.bodySmall.copyWith(
        //         //         color: const Color(0xFFFF467E),
        //         //         fontSize: 11.sp,
        //         //         fontWeight: FontWeight.w600,
        //         //       ),
        //         //     ),
        //         //   ),
        //         // ],
        //         if (_crossPostPlatforms.isNotEmpty) ...[
        //           SizedBox(width: 10.w),
        //
        //           /// ✅ ALL SELECTED
        //           if (_crossPostPlatforms.length ==
        //               CrossPostPlatform.values.length)
        //             Row(
        //               children: CrossPostPlatform.values.map((platform) {
        //                 return Padding(
        //                   padding: EdgeInsets.only(right: 6.w),
        //                   child: Container(
        //                     width: 22.w,
        //                     height: 22.w,
        //                     padding: EdgeInsets.all(3.w),
        //                     decoration: BoxDecoration(
        //                       color: const Color(0xFFFF467E).withOpacity(0.15),
        //                       borderRadius: BorderRadius.circular(6.r),
        //                     ),
        //                     child: Image.asset(
        //                       platform.assetPath,
        //                       fit: BoxFit.contain,
        //                     ),
        //                   ),
        //                 );
        //               }).toList(),
        //             )
        //
        //           /// ✅ NORMAL SELECTED
        //           else
        //             Row(
        //               children: _crossPostPlatforms.map((platform) {
        //                 return Padding(
        //                   padding: EdgeInsets.only(right: 6.w),
        //                   child: Container(
        //                     width: 22.w,
        //                     height: 22.w,
        //                     padding: EdgeInsets.all(3.w),
        //                     decoration: BoxDecoration(
        //                       color: const Color(0xFFFF467E).withOpacity(0.15),
        //                       borderRadius: BorderRadius.circular(6.r),
        //                     ),
        //                     child: Image.asset(
        //                       platform.assetPath,
        //                       fit: BoxFit.contain,
        //                     ),
        //                   ),
        //                 );
        //               }).toList(),
        //             ),
        //         ],
        //         const Spacer(),
        //         Icon(Icons.chevron_right, color: Colors.white54, size: 24.w),
        //       ],
        //     ),
        //   ),
        // ),

        ///New Cross Posting
        GestureDetector(
          onTap: openCrossPostingSheet,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Row(
              children: [
                Text(
                  'Cross-posting',
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 13.sp,
                  ),
                ),
                const Spacer(),
                Icon(Icons.chevron_right, color: Colors.white54, size: 24.w),
              ],
            ),
          ),
        ),
        // if (selectedNames.isNotEmpty)
        //   Text(
        //     // 'Selected: $selectedNames',
        // 'Selected: ${selectedNames.join(", ")}',
        //     style: TextStyle(
        //       color: Colors.white70,
        //       fontSize: 12.sp,
        //     ),
        //   ),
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
                        color: const Color(0xFF7B61FF),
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

        // if (selectedNames.isNotEmpty)
        //   Padding(
        //     padding: EdgeInsets.only(top: 8.h),
        //     child: Wrap(
        //       spacing: 8.w,
        //       runSpacing: 6.h,
        //       children: _platforms
        //           .where((e) => e.isSelected)
        //           .map((e) => Container(
        //         padding: EdgeInsets.symmetric(
        //           horizontal: 10.w,
        //           vertical: 6.h,
        //         ),
        //         decoration: BoxDecoration(
        //           color: Colors.white.withOpacity(0.08),
        //           borderRadius: BorderRadius.circular(20.r),
        //         ),
        //         child: Row(
        //           mainAxisSize: MainAxisSize.min,
        //           children: [
        //             /// ✅ PLATFORM ICON
        //             Image.asset(
        //               e.icon,
        //               width: 16.w,
        //               height: 16.w,
        //               fit: BoxFit.contain,
        //             ),
        //
        //             SizedBox(width: 6.w),
        //
        //             /// NAME
        //             Text(
        //               e.name,
        //               style: TextStyle(
        //                 color: Colors.white,
        //                 fontSize: 12.sp,
        //               ),
        //             ),
        //           ],
        //         ),
        //       ))
        //           .toList(),
        //     ),
        //   ),
      ],
    );
  }

  // void _handleHashtagDetection(String text) {
  //   final cursorPos = _captionController.selection.baseOffset;
  //
  //   if (cursorPos < 0) return;
  //
  //   final textBeforeCursor = text.substring(0, cursorPos);
  //   final match = RegExp(r"#(\w*)$").firstMatch(textBeforeCursor);
  //
  //   if (match != null) {
  //     final query = match.group(1)!;
  //
  //     final results = _hashtagSuggestions
  //         .where((tag) => tag.startsWith(query))
  //         .toList();
  //
  //     _showHashtagOverlay(results);
  //   } else {
  //     _removeOverlay();
  //   }
  // }
  void _handleHashtagDetection(String text) {
    final cursorPos = _captionController.selection.baseOffset;
    if (cursorPos < 0) return;

    final textBeforeCursor = text.substring(0, cursorPos);
    final match = RegExp(r"#(\w*)$").firstMatch(textBeforeCursor);

    if (match != null) {
      final query = match.group(1)!;

      final results = _hashtagSuggestions
          .where((tag) => tag.toLowerCase().startsWith(query.toLowerCase()))
          .toList();

      /// ✅ IMPORTANT FIX
      if (results.isEmpty) {
        _removeOverlay(); // no empty overlay
        return;
      }

      _showHashtagOverlay(results);
    } else {
      _removeOverlay();
    }
  }

  // void _showHashtagOverlay(List<String> suggestions) {
  //   _removeOverlay();
  //
  //   _hashtagOverlay = OverlayEntry(
  //     builder: (context) => Positioned(
  //       width: MediaQuery.of(context).size.width - 32,
  //       child: CompositedTransformFollower(
  //         link: _layerLink,
  //         offset: Offset(0, 50),
  //         child: Material(
  //           color: Color(0xFF1E1E1E),
  //           borderRadius: BorderRadius.circular(12),
  //           child: ListView(
  //             shrinkWrap: true,
  //             children: suggestions.map((tag) {
  //               return ListTile(
  //                 title: Text(
  //                   "#$tag",
  //                   style: TextStyle(color: Color(0xFF4FC3F7)),
  //                 ),
  //                 onTap: () => _insertHashtag(tag),
  //               );
  //             }).toList(),
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  //
  //   Overlay.of(context).insert(_hashtagOverlay!);
  // }
  void _showHashtagOverlay(List<String> suggestions) {
    _removeOverlay();

    _hashtagOverlay = OverlayEntry(
      builder: (context) => Positioned(
        width: MediaQuery.of(context).size.width - 32,
        child: CompositedTransformFollower(
          link: _layerLink,
          offset: Offset(0, 55),
          child: Material(
            color: Colors.transparent,
            child: Container(
              decoration: BoxDecoration(
                color: Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: ListView(
                shrinkWrap: true,
                children: suggestions.map((tag) {
                  return ListTile(
                    dense: true,
                    leading: Icon(
                      Icons.tag,
                      color: Color(0xFF4FC3F7),
                      size: 18,
                    ),
                    title: Text(
                      "#$tag",
                      style: TextStyle(
                        color: Color(0xFF4FC3F7),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: () => _insertHashtag(tag),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_hashtagOverlay!);
  }

  void _removeOverlay() {
    _hashtagOverlay?.remove();
    _hashtagOverlay = null;
  }
  // void _insertHashtag(String tag) {
  //   final text = _captionController.text;
  //   final cursorPos = _captionController.selection.baseOffset;
  //
  //   final textBefore = text.substring(0, cursorPos);
  //   final textAfter = text.substring(cursorPos);
  //
  //   final newText = textBefore.replaceAll(RegExp(r"#\w*$"), "#$tag ") + textAfter;
  //
  //   _captionController.text = newText;
  //   _captionController.selection = TextSelection.collapsed(
  //     offset: newText.length,
  //   );
  //
  //   if (!_hashtags.contains(tag)) {
  //     _hashtags.add(tag);
  //   }
  //
  //   _removeOverlay();
  //   setState(() {});
  // }

  void _insertHashtag(String tag) {
    final text = _captionController.text;
    final cursorPos = _captionController.selection.baseOffset;

    final textBefore = text.substring(0, cursorPos);
    final textAfter = text.substring(cursorPos);

    final newText =
        textBefore.replaceAll(RegExp(r"#\w*$"), "#$tag ") + textAfter;

    _captionController.text = newText;
    _captionController.selection = TextSelection.collapsed(
      offset: newText.length,
    );

    if (!_hashtags.contains(tag)) {
      _hashtags.add(tag);
    }

    _removeOverlay();
    setState(() {});
  }

  Widget _buildStyledCaption() {
    final words = _captionController.text.split(" ");

    return RichText(
      text: TextSpan(
        children: words.map((word) {
          if (word.startsWith("#")) {
            return TextSpan(
              text: "$word ",
              style: TextStyle(
                color: Color(0xFF4FC3F7),
                fontWeight: FontWeight.w600,
              ),
            );
          }
          return TextSpan(
            text: "$word ",
            style: TextStyle(color: Colors.white),
          );
        }).toList(),
      ),
    );
  }

  void _removeHashtag(String tag) {
    _hashtags.remove(tag);
    _captionController.text = _captionController.text.replaceAll("#$tag", "");
    setState(() {});
  }

  Widget _buildActionChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFFB388FF), size: 18.w),
            SizedBox(width: 4.w),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: const Color(0xFFBDBDBD),
                  fontSize: 11.sp,
                ),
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
                            borderRadius: BorderRadius.circular(14.r),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6C63FF), Color(0xFF9D4EDD)],
                            ),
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

  void _showInputBottomSheet({
    required String title,
    required TextEditingController controller,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // ✅ for blur effect
      builder: (context) {
        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(), // dismiss keyboard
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
                    /// 🔥 DRAG HANDLE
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
                      title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    SizedBox(height: 14.h),

                    /// 🔥 INPUT BOX (PREMIUM)
                    Container(
                      height: 40,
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
                        // decoration: const InputDecoration(
                        //   hintText: "Enter here...",
                        //   hintStyle: TextStyle(color: Color(0xFFA4A4A4)),
                        //   border: InputBorder.none,
                        // ),
                        decoration: InputDecoration(
                          hintText: "Enter here...",
                          hintStyle: const TextStyle(color: Color(0xFFA4A4A4)),

                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,

                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),

                    SizedBox(height: 20.h),

                    /// 🔥 DONE BUTTON (GRADIENT PREMIUM)
                    SizedBox(
                      width: double.infinity,
                      height: 48.h,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {});
                          Navigator.pop(context);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14.r),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6C63FF), Color(0xFF9D4EDD)],
                            ),
                          ),
                          child: Center(
                            child: Text(
                              "Done",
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

  // void _onPost() {
  //   if (widget.reelDraftPostId != null) {
  //     _deleteDraftAndCreatePost();
  //     return;
  //   }
  //   // Post directly to reel (preview screen handles Story vs Create choice)
  //   _submitPost();
  //
  // }

  bool _validatePostBeforeSubmit({required bool isVoteMode}) {
    final postTitle = isVoteMode
        ? _voteQuestionController.text.trim()
        : _titleController.text.trim();
    final caption = _captionController.text.trim();
    final hashtags = _hashtagController.text.trim();

    final description = CreateReelTextHelper.buildDescription(
      title: postTitle,
      caption: caption,
      hashtags: hashtags,
      voteQuestion: isVoteMode ? postTitle : null,
      emotionTag: widget.emotionTag,
      textPostContent: _activeTextPostContent,
    );

    final validationError = CreateReelTextHelper.validateForCreate(
      description: description,
      explicitTitle: postTitle,
      caption: caption,
    );

    setState(() {
      _captionError = null;
      _titleError = null;

      if (validationError == null) return;

      if (validationError.contains('Caption')) {
        _captionError = validationError;
      } else {
        _titleError = validationError;
      }
    });

    return validationError == null;
  }

  /// Ensures captured files still exist before showing optimistic "Posting..." UI.
  Future<bool> _validateLocalMediaBeforePost({
    List<SelectedImage>? images,
    List<SelectedVideo>? videos,
  }) async {
    if (_isAudioPost) return true;

    final imageList = images ?? _images;
    final videoList = videos ?? _videos;

    for (final image in imageList) {
      if (image.path.startsWith('http')) continue;
      if (!await File(image.path).exists()) {
        if (mounted) {
          AppSnackbar.showError(
            'Photo file is missing. Please go back and capture again.',
            context: context,
          );
        }
        return false;
      }
    }

    for (final video in videoList) {
      if (video.path.startsWith('http')) continue;
      if (!await File(video.path).exists()) {
        if (mounted) {
          AppSnackbar.showError(
            'Video file is missing. Please go back and record again.',
            context: context,
          );
        }
        return false;
      }
    }

    if (imageList.isEmpty && videoList.isEmpty && !widget.isTextPost) {
      if (mounted) {
        AppSnackbar.showError(
          'Add a photo or video before posting.',
          context: context,
        );
      }
      return false;
    }

    return true;
  }

  Future<void> _onPost() async {
    final isVoteMode =
        _selectedEffect?.id == 'vote' || widget.postMode == SocialPostMode.vote;

    final isEmotionMode =
        widget.postMode == SocialPostMode.emotions ||
        _selectedEffect?.id == 'emotions';

    if (!_validatePostBeforeSubmit(isVoteMode: isVoteMode)) {
      return;
    }

    if (widget.reelDraftPostId != null) {
      _deleteDraftAndCreatePost();
      return;
    }

    final shareTo = _shareToForReelCreate;
    final capturedViewport = SocialTextOverlayItem.overlayCanvasSize(context);
    final mediaQuery = MediaQuery.of(context);

    final reelProvider = context.read<SocialReelProvider>();
    final profileProvider = context.read<ProfileProvider>();
    final profile = profileProvider.userProfile;
    final senderName = profile != null
        ? '${profile.firstName} ${profile.lastName}'.trim()
        : profileProvider.profileName;
    final contentType = isVoteMode
        ? reel.ContentType.vote
        : isEmotionMode
        ? reel.ContentType.emotions
        : widget.isTextPost
        ? reel.ContentType.text
        : reel.ContentType.none;

    final crossPostTargets = _manualCrossPostTargets(shareTo);
    final crossPostCaption = _captionController.text.trim();
    final crossPostTitle = isVoteMode
        ? _voteQuestionController.text.trim()
        : _titleController.text.trim();

    final moreOptions = _moreOptions;

    final persistedImages = await PostUploadMediaStore.persistImages(_images);
    final persistedVideos = await PostUploadMediaStore.persistVideos(_videos);

    if (!await _validateLocalMediaBeforePost(
      images: persistedImages,
      videos: persistedVideos,
    )) {
      return;
    }

    if (mounted) {
      setState(() {
        _images = persistedImages;
        _videos = persistedVideos;
      });
    }

    var optimisticImagePaths = persistedImages.map((e) => e.path).toList();
    if (_isAudioPost) {
      final coverFile = await AudioPostCoverGenerator.generate(
        audioBgHex: widget.audioBg,
        textOverlays: _textOverlays,
        fallbackCanvas: capturedViewport,
      );
      if (coverFile != null) {
        optimisticImagePaths = [coverFile.path];
      }
    }

    final pendingReelId = reelProvider.prependOptimisticReel(
      OptimisticReelData(
        imagePaths: optimisticImagePaths,
        videoPaths: persistedVideos.map((e) => e.path).toList(),
        title: isVoteMode
            ? _voteQuestionController.text.trim()
            : _titleController.text.trim(),
        caption: _captionController.text.trim(),
        hashtags: _hashtagController.text.trim(),
        businessTagNames:
            _selectedBusinessName != null && _selectedBusinessName!.isNotEmpty
            ? [_selectedBusinessName!]
            : const [],
        senderName: senderName.isNotEmpty ? senderName : null,
        senderLogo: profileProvider.profileImagePath.isNotEmpty
            ? profileProvider.profileImagePath
            : profile?.userImage,
        senderBio: profile?.bio,
        createdBy: profile?.userId,
        selectedMusic: _selectedSong?.title,
        trackId: _selectedSong?.trackId,
        songImage: _selectedSong?.albumArtUrl,
        audioBg: widget.audioBg,
        audioPath: widget.audioPath,
        contentType: contentType,
        emotionTag: widget.emotionTag,
        textPostContent: _activeTextPostContent,
        effectName: _selectedEffect?.name,
        effectImagePath: _selectedEffect?.imagePath,
        isEffectApplied:
            _selectedEffect?.imagePath != null &&
            _selectedEffect!.imagePath.isNotEmpty,
        voteEnabled: isVoteMode,
        voteOptions: isVoteMode
            ? _voteOptionControllers.map((c) => c.text).toList()
            : null,
        locationAddress: _location,
        locationLat: _locationLat,
        locationLng: _locationLng,
        allowComments: moreOptions.allowComments,
      ),
    );

    if (!mounted) return;

    // Release DeepAR GL/camera before route teardown so upload does not race native dispose.
    final deepAR = DeepARService.instance;
    if (deepAR.isInitialized && !deepAR.isDisposing) {
      try {
        await deepAR.dispose();
      } catch (e) {
        debugPrint('Post: DeepAR dispose before navigation failed: $e');
      }
      await Future<void>.delayed(const Duration(milliseconds: 350));
    }

    if (!mounted) return;

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    context.go('${AppRoutes.socialNavigation}?refresh=true&t=$timestamp');

    unawaited(
      _finishPostInBackground(
        pendingReelId: pendingReelId,
        reelProvider: reelProvider,
        shareTo: shareTo,
        isVoteMode: isVoteMode,
        isEmotionMode: isEmotionMode,
        crossPostTargets: crossPostTargets,
        crossPostCaption: crossPostCaption,
        crossPostTitle: crossPostTitle,
        viewportSize: capturedViewport,
        screenSize: mediaQuery.size,
        screenPadding: mediaQuery.padding,
        images: List<SelectedImage>.from(persistedImages),
        videos: List<SelectedVideo>.from(persistedVideos),
        textOverlays: List<SocialTextOverlayItem>.from(_textOverlays),
        moreOptions: moreOptions,
      ),
    );
  }

  /// Effect thumbnail for API — skip bundled asset paths (not uploadable / blocks post).
  String? _effectImageForUpload() {
    final path = _selectedEffect?.imagePath;
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('assets/')) return null;
    if (path.startsWith('http')) return path;
    return null;
  }

  /// Prepares media (overlay burn + FFmpeg for long videos) then uploads in background.
  Future<void> _finishPostInBackground({
    required String pendingReelId,
    required SocialReelProvider reelProvider,
    required List<String>? shareTo,
    required bool isVoteMode,
    required bool isEmotionMode,
    required List<Map<String, String>> crossPostTargets,
    required String crossPostCaption,
    required String crossPostTitle,
    required Size viewportSize,
    required Size screenSize,
    required EdgeInsets screenPadding,
    required List<SelectedImage> images,
    required List<SelectedVideo> videos,
    required List<SocialTextOverlayItem> textOverlays,
    required PostMoreOptions moreOptions,
  }) async {
    try {
      await _runFinishPostInBackground(
        pendingReelId: pendingReelId,
        reelProvider: reelProvider,
        shareTo: shareTo,
        isVoteMode: isVoteMode,
        isEmotionMode: isEmotionMode,
        crossPostTargets: crossPostTargets,
        crossPostCaption: crossPostCaption,
        crossPostTitle: crossPostTitle,
        viewportSize: viewportSize,
        screenSize: screenSize,
        screenPadding: screenPadding,
        images: images,
        videos: videos,
        textOverlays: textOverlays,
        moreOptions: moreOptions,
      ).timeout(
        const Duration(minutes: 5),
        onTimeout: () {
          throw TimeoutException('Post upload timed out');
        },
      );
    } on TimeoutException catch (e) {
      debugPrint('Background post timed out: $e');
      reelProvider.onPostUploadFailed(pendingReelId);
      AppSnackbar.showError(
        'Upload took too long. Check your connection and try again.',
      );
    } catch (e, stackTrace) {
      debugPrint('Background post failed: $e\n$stackTrace');
      reelProvider.onPostUploadFailed(pendingReelId);
      AppSnackbar.showError(
        'Could not publish your post. Please try again.',
      );
    }
  }

  Future<void> _runFinishPostInBackground({
    required String pendingReelId,
    required SocialReelProvider reelProvider,
    required List<String>? shareTo,
    required bool isVoteMode,
    required bool isEmotionMode,
    required List<Map<String, String>> crossPostTargets,
    required String crossPostCaption,
    required String crossPostTitle,
    required Size viewportSize,
    required Size screenSize,
    required EdgeInsets screenPadding,
    required List<SelectedImage> images,
    required List<SelectedVideo> videos,
    required List<SocialTextOverlayItem> textOverlays,
    required PostMoreOptions moreOptions,
  }) async {
    final skipHeavyMediaPrep =
        textOverlays.isEmpty && videos.isEmpty && images.isNotEmpty;

    List<SelectedImage> imagesForUpload;
    List<SelectedVideo> videosForUpload;

    if (skipHeavyMediaPrep) {
      debugPrint('AR/simple photo post: skipping overlay FFmpeg prep');
      imagesForUpload = images;
      videosForUpload = videos;
    } else {
      imagesForUpload = await _burnTextOverlaysOnImages(
        images: images,
        textOverlays: textOverlays,
        fallbackCanvas: viewportSize,
        updateState: false,
      ).timeout(
        const Duration(seconds: 90),
        onTimeout: () {
          throw TimeoutException('Image processing timed out');
        },
      );
      imagesForUpload = await _burnTextOverlaysOnAudioCoverImage(
        images: imagesForUpload,
        textOverlays: textOverlays,
        fallbackCanvas: viewportSize,
        updateState: false,
      );

      videosForUpload = await _prepareVideosWithTextOverlays(
        videos: videos,
        textOverlays: textOverlays,
        viewportSize: viewportSize,
        screenSize: screenSize,
        screenPadding: screenPadding,
      ).timeout(
        const Duration(minutes: 3),
        onTimeout: () {
          throw TimeoutException('Video processing timed out');
        },
      );
    }

    await SubmitHelper.submitPostInBackground(
        reelProvider: reelProvider,
        pendingReelId: pendingReelId,
        images: imagesForUpload,
        videos: videosForUpload,
        title: isVoteMode
            ? _voteQuestionController.text.trim()
            : _titleController.text.trim(),
        caption: _captionController.text.trim(),
        hashtags: _hashtagController.text.trim(),
        shareTo: shareTo,
        location: _location,
        locationLat: _locationLat,
        locationLng: _locationLng,
        link: _linkController.text.trim().isNotEmpty
            ? _linkController.text.trim()
            : null,
        isVisibility: _visibility == 'Everyone can view this post',
        selectedMusic: _selectedSong?.title,
        trackId: _selectedSong?.trackId,
        songImage: _selectedSong?.albumArtUrl,
        effectImage: _effectImageForUpload(),
        effectName: _selectedEffect?.name,
        taggedUserIds: _taggedFriends.map((f) => f.id).toList(),
        businessTags: _buildBusinessTagPayload(),
        voteEnabled: isVoteMode,
        voteOptions: isVoteMode
            ? _voteOptionControllers.map((c) => c.text).toList()
            : null,
        voteExpiry: isVoteMode
            ? DateTime.now().add(const Duration(hours: 24)).toIso8601String()
            : null,
        contentType: isVoteMode
            ? reel.ContentType.vote
            : isEmotionMode
            ? reel.ContentType.emotions
            : widget.isTextPost
            ? reel.ContentType.text
            : reel.ContentType.none,
        emotionTag: widget.emotionTag,
        moodBackground: isEmotionMode ? widget.emotionTag : null,
        emotionVisibility: widget.emotionVisibility,
        audioPath: widget.audioPath,
        audioBg: widget.audioBg,
        textPostContent: _activeTextPostContent,
        policies: _postVisibility == PostVisibility.everyone
            ? 'Everyone'
            : _postVisibility == PostVisibility.friends
            ? 'Friends'
            : 'Only Me',
        allowComments: moreOptions.allowComments,
        allowReuseOfContent: moreOptions.allowReuse,
        contentDisclosureAds: moreOptions.contentDisclosureAds,
        alternativeText: moreOptions.alternativeText,
        aiGeneratedContent: moreOptions.aiGeneratedContent,
        identifySimilarProducts: moreOptions.identifySimilarProducts,
        allowVisualSearch: moreOptions.allowVisualSearch,
        saveToDevice: moreOptions.saveToDevice,
        saveWithWatermark: moreOptions.saveWithWatermark,
        audienceControl: moreOptions.audienceControls ? '18_plus' : 'public',
      );

    if (crossPostTargets.isNotEmpty) {
      try {
        await _publishCrossPostInBackground(
          targets: crossPostTargets,
          caption: crossPostCaption,
          title: crossPostTitle,
          videosForUpload: videosForUpload,
        );
      } catch (e, stackTrace) {
        debugPrint(
          'Cross-post publish failed (reel may still be created): $e\n'
          '$stackTrace',
        );
      }
    }
  }

  void _handleCreatePost() {
    unawaited(_onPost()); // pura existing code untouched
  }

  // void _showPostOptionsBottomSheet() {
  //   if (!_isTermsAccepted) {
  //     AppSnackbar.showError(
  //       "Please accept terms before posting",
  //       context: context,
  //     );
  //     return;
  //   }
  //   showModalBottomSheet(
  //     context: context,
  //     backgroundColor: const Color(0xFF1E1E1E),
  //     shape: RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
  //     ),
  //     builder: (_) {
  //       return Padding(
  //         padding: EdgeInsets.only(
  //           left: 16.w,
  //           right: 16.w,
  //           bottom: MediaQuery.of(context).padding.bottom + 16.h,
  //           top: 12.h,
  //         ),
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             /// drag handle
  //             Container(
  //               width: 40.w,
  //               height: 4.h,
  //               margin: EdgeInsets.only(bottom: 16.h),
  //               decoration: BoxDecoration(
  //                 color: Colors.white30,
  //                 borderRadius: BorderRadius.circular(10.r),
  //               ),
  //             ),
  //
  //             /// CREATE POST
  //             // _buildOptionTile(
  //             //   icon: Icons.play_arrow_outlined,
  //             //   title: "Create Post",
  //             //   onTap: () {
  //             //     Navigator.pop(context);
  //             //     _handleCreatePost(); // 👈 same old flow
  //             //   },
  //             // ),
  //             //
  //             // SizedBox(height: 12.h),
  //             //
  //             // /// CREATE STORY
  //             // _buildOptionTile(
  //             //   icon: Icons.history,
  //             //   title: "Create Story",
  //             //   onTap: () {
  //             //     Navigator.pop(context);
  //             //     _submitStory(); // 👈 tumhara existing method
  //             //   },
  //             // ),
  //             /// CREATE POST
  //             _buildOptionTile(
  //               iconPath: post, // ✅ SVG
  //               title: "Create Post",
  //               onTap: () {
  //                 Navigator.pop(context);
  //                 _handleCreatePost();
  //               },
  //             ),
  //
  //             SizedBox(height: 12.h),
  //
  //             /// CREATE STORY
  //             _buildOptionTile(
  //               iconPath: story, // ✅ SVG
  //               title: "Create Story",
  //               onTap: () {
  //                 Navigator.pop(context);
  //                 _submitStory();
  //               },
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }

  bool _allowStoryDownload = false; // ✅ default off
  Future<void> _showPostOptionsBottomSheet() async {
    final title = _titleController.text.trim();
    final caption = _captionController.text.trim();

    /// 🔒 Guard: Terms not accepted
    if (title.length > 50) {
      AppSnackbar.showError("Title max 50 characters", context: context);
      return;
    }

    if (caption.length > 200) {
      AppSnackbar.showError("Caption max 200 characters", context: context);
      return;
    }

    /// ✅ VIDEO CHECK
    if (_videos.isNotEmpty) {
      final file = File(_videos.first.path);

      final isValid = await validateVideo(file);
      if (!isValid) return;
    }

    if (!_isTermsAccepted) {
      AppSnackbar.showErrorBottom(
        "Please accept terms before posting",
        context: context,
      );
      return;
    }

    /// 🔥 Prevent multiple bottom sheets
    if (ModalRoute.of(context)?.isCurrent != true) return;

    final hasMultipleMedia = _images.length + _videos.length > 1;
    if (hasMultipleMedia) {
      _handleCreatePost();
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // ✅ better responsiveness
      backgroundColor: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 16.w,
              right: 16.w,
              bottom:
                  MediaQuery.of(bottomSheetContext).viewInsets.bottom + 16.h,
              top: 12.h,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// 🔹 Drag Handle
                Container(
                  width: 40.w,
                  height: 4.h,
                  margin: EdgeInsets.only(bottom: 16.h),
                  decoration: BoxDecoration(
                    color: Colors.white30,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),

                /// 🔹 CREATE POST
                _buildOptionTile(
                  iconPath: post,
                  title: "Create Post",
                  onTap: () {
                    Navigator.pop(bottomSheetContext); // ✅ safe pop
                    _handleCreatePost();
                  },
                ),

                SizedBox(height: 12.h),

                /// 🔹 CREATE STORY
                _buildOptionTile(
                  iconPath: story,
                  title: "Create Story",
                  // onTap: () {
                  //   Navigator.pop(bottomSheetContext); // ✅ safe pop
                  //   _submitStory();
                  // },
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    _showStoryDownloadConfirmation(); // ✅ UPDATED
                  },
                ),

                SizedBox(height: 10.h),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<bool> validateVideo(File file) async {
    try {
      /// ✅ SIZE CHECK (100MB)
      final sizeInBytes = await file.length();
      final sizeInMB = sizeInBytes / (1024 * 1024);

      if (sizeInMB > 100) {
        AppSnackbar.showErrorBottom(
          "Video must be less than 100MB",
          context: context,
        );
        return false;
      }

      /// ✅ DURATION CHECK (60 sec)
      final controller = VideoPlayerController.file(file);
      await controller.initialize();

      final duration = controller.value.duration;
      controller.dispose();

      if (duration.inSeconds > 60) {
        AppSnackbar.showErrorBottom(
          "Video must be less than 60 seconds",
          context: context,
        );
        return false;
      }

      return true;
    } catch (e) {
      AppSnackbar.showError("Failed to validate video", context: context);
      return false;
    }
  }

  static const post = 'assets/icons/social/post.svg';
  static const story = 'assets/icons/social/story.svg';

  Widget _buildOptionTile({
    String? iconPath, // ✅ SVG support
    IconData? icon, // ✅ fallback (optional)
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 64.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: Row(
          children: [
            /// ✅ SVG OR ICON (no break)
            if (iconPath != null)
              SvgPicture.asset(
                iconPath,
                width: 22.w,
                height: 22.h,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              )
            else if (icon != null)
              Icon(icon, color: Colors.white, size: 22.w),

            SizedBox(width: 12.w),

            Text(
              title,
              style: TextStyle(
                color: Colors.white,
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showStoryDownloadConfirmation() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16.w,
                  right: 16.w,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16.h,
                  top: 12.h,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    /// 🔹 Drag Handle
                    Container(
                      width: 40.w,
                      height: 4.h,
                      margin: EdgeInsets.only(bottom: 16.h),
                      decoration: BoxDecoration(
                        color: Colors.white30,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),

                    /// 🔹 Title
                    Text(
                      "Story Download Settings",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    SizedBox(height: 16.h),

                    /// 🔹 CHECKBOX OPTION
                    GestureDetector(
                      onTap: () {
                        setModalState(() {
                          _allowStoryDownload = !_allowStoryDownload;
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 14.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Row(
                          children: [
                            /// Checkbox UI
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 22.w,
                              height: 22.w,
                              decoration: BoxDecoration(
                                color: _allowStoryDownload
                                    ? const Color(0xFF7B61FF)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(6.r),
                                border: Border.all(
                                  color: _allowStoryDownload
                                      ? const Color(0xFF7B61FF)
                                      : Colors.white54,
                                  width: 1.5,
                                ),
                              ),
                              child: _allowStoryDownload
                                  ? Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 16.w,
                                    )
                                  : null,
                            ),

                            SizedBox(width: 12.w),

                            Expanded(
                              child: Text(
                                "Allow users to download this story",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 20.h),

                    /// 🔹 CONTINUE BUTTON
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);

                        /// 🔥 Pass value to story API
                        _submitStory(allowDownload: _allowStoryDownload);
                      },
                      child: Container(
                        width: double.infinity,
                        height: 48.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14.r),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6C63FF), Color(0xFF9D4EDD)],
                          ),
                        ),
                        child: Center(
                          child: Text(
                            "Continue",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 8.h),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Future<void> _submitPost() async {
  //   final isVoteMode =
  //       _selectedEffect?.id == 'vote' || widget.postMode == SocialPostMode.vote;
  //   final isEmotionMode = widget.postMode == SocialPostMode.emotions ||
  //       _selectedEffect?.id == 'emotions';
  //   await CreatePostService.submitPost(
  //     context: context,
  //     images: _images,
  //     videos: _videos,
  //     title: isVoteMode
  //         ? _voteQuestionController.text.trim()
  //         : _titleController.text.trim(),
  //     caption: _captionController.text.trim(),
  //     hashtags: _hashtagController.text.trim(),
  //     location: _location,
  //     locationLat: _locationLat,
  //     locationLng: _locationLng,
  //     link: _linkController.text.trim().isNotEmpty
  //         ? _linkController.text.trim()
  //         : null,
  //     isVisibility: _visibility == 'Everyone can view this post',
  //     selectedMusic: _selectedSong?.title,
  //     trackId: _selectedSong?.trackId,
  //     songImage: _selectedSong?.albumArtUrl,
  //     effectImage: _selectedEffect?.imagePath,
  //     effectName: _selectedEffect?.name,
  //     taggedUserIds: _taggedFriends.map((f) => f.id).toList(),
  //     isPostingNotifier: _isPostingNotifier,
  //     voteEnabled: isVoteMode,
  //     voteOptions: isVoteMode
  //         ? _voteOptionControllers.map((c) => c.text).toList()
  //         : null,
  //     voteExpiry: isVoteMode
  //         ? DateTime.now().add(const Duration(hours: 24)).toIso8601String()
  //         : null,
  //     contentType: isVoteMode
  //         ? reel.ContentType.vote
  //         : isEmotionMode
  //         ? reel.ContentType.emotions
  //         : widget.isTextPost
  //         ? reel.ContentType.text
  //         : reel.ContentType.none,
  //     emotionTag: widget.emotionTag,
  //     moodBackground: isEmotionMode ? widget.emotionTag : null,
  //     emotionVisibility: widget.emotionVisibility,
  //     audioPath: widget.audioPath,
  //     audioBg: widget.audioBg,
  //     textPostContent: widget.textPostContent,
  //     policies: _postVisibility == PostVisibility.everyone
  //         ? 'Everyone'
  //         : _postVisibility == PostVisibility.friends
  //             ? 'Friends'
  //             : 'Only Me',
  //     allowComments: _moreOptions.allowComments,
  //     allowReuseOfContent: _moreOptions.allowReuse,
  //     contentDisclosureAds: _moreOptions.contentDisclosureAds,
  //     alternativeText: _moreOptions.alternativeText,
  //     aiGeneratedContent: _moreOptions.aiGeneratedContent,
  //     identifySimilarProducts: _moreOptions.identifySimilarProducts,
  //     allowVisualSearch: _moreOptions.allowVisualSearch,
  //     saveToDevice: _moreOptions.saveToDevice,
  //     saveWithWatermark: _moreOptions.saveWithWatermark,
  //     audienceControl: _moreOptions.audienceControls ? '18_plus' : 'public',
  //   );
  // }

  Future<void> _submitPost() async {
    final isVoteMode =
        _selectedEffect?.id == 'vote' || widget.postMode == SocialPostMode.vote;

    final isEmotionMode =
        widget.postMode == SocialPostMode.emotions ||
        _selectedEffect?.id == 'emotions';

    // final shareTo = _crossPostPlatforms
    //     .map((e) => e.apiValue)
    //     .toList();
    final shareTo = _shareToForReelCreate;
    final crossPostTargets = _manualCrossPostTargets(shareTo);
    final crossPostCaption = _captionController.text.trim();
    final crossPostTitle = isVoteMode
        ? _voteQuestionController.text.trim()
        : _titleController.text.trim();

    print('======== SHARE TO DEBUG ========');
    for (final p in _platforms) {
      print(
        '  ${p.id}: connected=${p.isConnected}, selected=${p.isSelected}',
      );
    }
    print('shareTo for Reel/create => $shareTo');
    print('================================');

    await _burnTextOverlaysOnImages();
    await _burnTextOverlaysOnAudioCoverImage();

    try {
      final videosForUpload = await _prepareVideosWithTextOverlays();
      if (!mounted) return;
      await CreatePostService.submitPost(
        context: context,
        images: _images,
        videos: videosForUpload,
        title: isVoteMode
            ? _voteQuestionController.text.trim()
            : _titleController.text.trim(),
        caption: _captionController.text.trim(),
        hashtags: _hashtagController.text.trim(),
        shareTo: shareTo,
        location: _location,
        locationLat: _locationLat,
        locationLng: _locationLng,
        link: _linkController.text.trim().isNotEmpty
            ? _linkController.text.trim()
            : null,
        isVisibility: _visibility == 'Everyone can view this post',
        selectedMusic: _selectedSong?.title,
        trackId: _selectedSong?.trackId,
        songImage: _selectedSong?.albumArtUrl,
        effectImage: _selectedEffect?.imagePath,
        effectName: _selectedEffect?.name,
        taggedUserIds: _taggedFriends.map((f) => f.id).toList(),
        businessTags: _buildBusinessTagPayload(),
        voteEnabled: isVoteMode,
        voteOptions: isVoteMode
            ? _voteOptionControllers.map((c) => c.text).toList()
            : null,
        voteExpiry: isVoteMode
            ? DateTime.now().add(const Duration(hours: 24)).toIso8601String()
            : null,
        contentType: isVoteMode
            ? reel.ContentType.vote
            : isEmotionMode
            ? reel.ContentType.emotions
            : widget.isTextPost
            ? reel.ContentType.text
            : reel.ContentType.none,
        emotionTag: widget.emotionTag,
        moodBackground: isEmotionMode ? widget.emotionTag : null,
        emotionVisibility: widget.emotionVisibility,
        audioPath: widget.audioPath,
        audioBg: widget.audioBg,
        textPostContent: _activeTextPostContent,
        policies: _postVisibility == PostVisibility.everyone
            ? 'Everyone'
            : _postVisibility == PostVisibility.friends
            ? 'Friends'
            : 'Only Me',
        allowComments: _moreOptions.allowComments,
        allowReuseOfContent: _moreOptions.allowReuse,
        contentDisclosureAds: _moreOptions.contentDisclosureAds,
        alternativeText: _moreOptions.alternativeText,
        aiGeneratedContent: _moreOptions.aiGeneratedContent,
        identifySimilarProducts: _moreOptions.identifySimilarProducts,
        allowVisualSearch: _moreOptions.allowVisualSearch,
        saveToDevice: _moreOptions.saveToDevice,
        saveWithWatermark: _moreOptions.saveWithWatermark,
        audienceControl: _moreOptions.audienceControls ? '18_plus' : 'public',
        // isPostingNotifier: _isPostingNotifier,
      );

      /// =========================
      /// CROSS-POST PUBLISH (X, YouTube, etc.)
      /// =========================

      if (crossPostTargets.isNotEmpty) {
        await _publishCrossPostInBackground(
          targets: crossPostTargets,
          caption: crossPostCaption,
          title: crossPostTitle,
          videosForUpload: videosForUpload,
        );
      }
    } catch (e, stackTrace) {
      debugPrint('Post failed: $e\n$stackTrace');
    }
  }

  // Future<void> _submitStory() async {
  //   final isVoteMode =
  //       _selectedEffect?.id == 'vote' || widget.postMode == SocialPostMode.vote;
  //   final isEmotionMode = widget.postMode == SocialPostMode.emotions ||
  //       _selectedEffect?.id == 'emotions';
  //   await CreatePostService.submitStory(
  //     context: context,
  //     images: _images,
  //     videos: _videos,
  //     title: isVoteMode
  //         ? _voteQuestionController.text.trim()
  //         : _titleController.text.trim(),
  //     caption: _captionController.text.trim(),
  //     hashtags: _hashtagController.text.trim(),
  //     location: _location,
  //     locationLat: _locationLat,
  //     locationLng: _locationLng,
  //     link: _linkController.text.trim().isNotEmpty
  //         ? _linkController.text.trim()
  //         : null,
  //     isVisibility: _visibility == 'Everyone can view this post',
  //     selectedMusic: _selectedSong?.title,
  //     trackId: _selectedSong?.trackId,
  //     songImage: _selectedSong?.albumArtUrl,
  //     effectImage: _selectedEffect?.imagePath,
  //     effectName: _selectedEffect?.name,
  //     taggedUserIds: _taggedFriends.map((f) => f.id).toList(),
  //     isPostingNotifier: _isPostingNotifier,
  //     voteEnabled: isVoteMode,
  //     voteOptions: isVoteMode
  //         ? _voteOptionControllers.map((c) => c.text).toList()
  //         : null,
  //     voteExpiry: isVoteMode
  //         ? DateTime.now().add(const Duration(hours: 24)).toIso8601String()
  //         : null,
  //     contentType: isVoteMode
  //         ? reel.ContentType.vote
  //         : isEmotionMode
  //         ? reel.ContentType.emotions
  //         : reel.ContentType.none,
  //     emotionTag: widget.emotionTag,
  //     moodBackground: isEmotionMode ? widget.emotionTag : null,
  //     audioPath: widget.audioPath,
  //     audioBg: widget.audioBg,
  //   );
  // }

  // Future<void> _submitStory({bool allowDownload = false}) async {
  //   print("Story Download Allowed: $allowDownload");
  //
  //   if (_images.isEmpty && _videos.isEmpty) {
  //     AppSnackbar.showError(
  //       'Please select at least one image or video.',
  //       context: context,
  //     );
  //     return;
  //   }
  //
  //   // ✅ Instant navigation
  //   final timestamp = DateTime.now().millisecondsSinceEpoch;
  //   context.go('${AppRoutes.socialNavigation}?refresh=true&t=$timestamp');
  //
  //   // ✅ Background upload (same pattern as preview screen)
  //   Future(() async {
  //     try {
  //       final videosForUpload = await _prepareVideosWithTextOverlays();
  //
  //       final isVoteMode =
  //           _selectedEffect?.id == 'vote' || widget.postMode == SocialPostMode.vote;
  //
  //       final isEmotionMode =
  //           widget.postMode == SocialPostMode.emotions ||
  //               _selectedEffect?.id == 'emotions';
  //
  //       await CreatePostService.submitStory(
  //         context: context,
  //         images: _images,
  //         videos: videosForUpload,
  //         title: isVoteMode
  //             ? _voteQuestionController.text.trim()
  //             : _titleController.text.trim(),
  //         caption: _captionController.text.trim(),
  //         hashtags: _hashtagController.text.trim(),
  //         location: _location,
  //         locationLat: _locationLat,
  //         locationLng: _locationLng,
  //         link: _linkController.text.trim().isNotEmpty
  //             ? _linkController.text.trim()
  //             : null,
  //         isVisibility: _visibility == 'Everyone can view this post',
  //         selectedMusic: _selectedSong?.title,
  //         trackId: _selectedSong?.trackId,
  //         songImage: _selectedSong?.albumArtUrl,
  //         effectImage: _selectedEffect?.imagePath,
  //         effectName: _selectedEffect?.name,
  //         taggedUserIds: _taggedFriends.map((f) => f.id).toList(),
  //         isPostingNotifier: _isPostingNotifier,
  //         voteEnabled: isVoteMode,
  //         voteOptions: isVoteMode
  //             ? _voteOptionControllers.map((c) => c.text).toList()
  //             : null,
  //         voteExpiry: isVoteMode
  //             ? DateTime.now()
  //             .add(const Duration(hours: 24))
  //             .toIso8601String()
  //             : null,
  //         contentType: isVoteMode
  //             ? reel.ContentType.vote
  //             : isEmotionMode
  //             ? reel.ContentType.emotions
  //             : reel.ContentType.none,
  //         emotionTag: widget.emotionTag,
  //         moodBackground: isEmotionMode ? widget.emotionTag : null,
  //         audioPath: widget.audioPath,
  //         audioBg: widget.audioBg,
  //       );
  //     } catch (e) {
  //       debugPrint("Story upload error: $e");
  //     }
  //   });
  // }

  Future<void> _submitStory({bool allowDownload = false}) async {
    print("Story Download Allowed: $allowDownload");

    if (_images.isEmpty && _videos.isEmpty && !_isAudioPost) {
      AppSnackbar.showError(
        'Please select at least one image or video.',
        context: context,
      );
      return;
    }

    // ✅ Instant navigation
    // final timestamp = DateTime.now().millisecondsSinceEpoch;
    // context.go('${AppRoutes.socialNavigation}?refresh=true&t=$timestamp');

    // ✅ Background upload (same pattern as preview screen)
    // Future(() async {
    //   try {
    //     final videosForUpload = await _prepareVideosWithTextOverlays();
    //
    //     final isVoteMode =
    //         _selectedEffect?.id == 'vote' || widget.postMode == SocialPostMode.vote;
    //
    //     final isEmotionMode =
    //         widget.postMode == SocialPostMode.emotions ||
    //             _selectedEffect?.id == 'emotions';
    //
    //     await CreatePostService.submitStory(
    //       context: context,
    //       images: _images,
    //       videos: videosForUpload,
    //       title: isVoteMode
    //           ? _voteQuestionController.text.trim()
    //           : _titleController.text.trim(),
    //       caption: _captionController.text.trim(),
    //       hashtags: _hashtagController.text.trim(),
    //       location: _location,
    //       locationLat: _locationLat,
    //       locationLng: _locationLng,
    //       link: _linkController.text.trim().isNotEmpty
    //           ? _linkController.text.trim()
    //           : null,
    //       isVisibility: _visibility == 'Everyone can view this post',
    //       selectedMusic: _selectedSong?.title,
    //       trackId: _selectedSong?.trackId,
    //       songImage: _selectedSong?.albumArtUrl,
    //       effectImage: _selectedEffect?.imagePath,
    //       effectName: _selectedEffect?.name,
    //       taggedUserIds: _taggedFriends.map((f) => f.id).toList(),
    //       isPostingNotifier: _isPostingNotifier,
    //       voteEnabled: isVoteMode,
    //       voteOptions: isVoteMode
    //           ? _voteOptionControllers.map((c) => c.text).toList()
    //           : null,
    //       voteExpiry: isVoteMode
    //           ? DateTime.now()
    //           .add(const Duration(hours: 24))
    //           .toIso8601String()
    //           : null,
    //       contentType: isVoteMode
    //           ? reel.ContentType.vote
    //           : isEmotionMode
    //           ? reel.ContentType.emotions
    //           : reel.ContentType.none,
    //       emotionTag: widget.emotionTag,
    //       moodBackground: isEmotionMode ? widget.emotionTag : null,
    //       audioPath: widget.audioPath,
    //       audioBg: widget.audioBg,
    //     );
    //   } catch (e) {
    //     debugPrint("Story upload error: $e");
    //   }
    // });
    Future(() async {
      try {
        final videosForUpload = await _prepareVideosWithTextOverlays();

        final isVoteMode =
            _selectedEffect?.id == 'vote' ||
            widget.postMode == SocialPostMode.vote;

        final isEmotionMode =
            widget.postMode == SocialPostMode.emotions ||
            _selectedEffect?.id == 'emotions';

        var imagesForStory = List<SelectedImage>.from(_images);
        if (_isAudioPost) {
          imagesForStory = await _burnTextOverlaysOnAudioCoverImage(
            images: const [],
            updateState: false,
          );
        }

        await CreatePostService.submitStory(
          context: context,
          images: imagesForStory,
          videos: _isAudioPost ? const [] : videosForUpload,
          title: isVoteMode
              ? _voteQuestionController.text.trim()
              : _titleController.text.trim(),
          caption: _captionController.text.trim(),
          hashtags: _hashtagController.text.trim(),
          location: _location,
          locationLat: _locationLat,
          locationLng: _locationLng,
          link: _linkController.text.trim().isNotEmpty
              ? _linkController.text.trim()
              : null,
          isVisibility: _visibility == 'Everyone can view this post',
          selectedMusic: _selectedSong?.title,
          trackId: _selectedSong?.trackId,
          songImage: _selectedSong?.albumArtUrl,
          effectImage: _selectedEffect?.imagePath,
          effectName: _selectedEffect?.name,
          taggedUserIds: _taggedFriends.map((f) => f.id).toList(),
          isPostingNotifier: _isPostingNotifier,
          voteEnabled: isVoteMode,
          voteOptions: isVoteMode
              ? _voteOptionControllers.map((c) => c.text).toList()
              : null,
          voteExpiry: isVoteMode
              ? DateTime.now().add(const Duration(hours: 24)).toIso8601String()
              : null,
          contentType: isVoteMode
              ? reel.ContentType.vote
              : isEmotionMode
              ? reel.ContentType.emotions
              : reel.ContentType.none,
          emotionTag: widget.emotionTag,
          moodBackground: isEmotionMode ? widget.emotionTag : null,
          audioPath: widget.audioPath,
          audioBg: widget.audioBg,
          allowDownload: allowDownload,
        );

        // ✅🔥 ADD THIS (MAIN FIX)
        if (context.mounted) {
          final timestamp = DateTime.now().millisecondsSinceEpoch;

          context.go('${AppRoutes.socialNavigation}?refresh=true&t=$timestamp');
        }
      } catch (e) {
        debugPrint("Story upload error: $e");
      }
    });
  }

  Future<void> _deleteDraftAndCreatePost() async {
    final reelDraftPostId = widget.reelDraftPostId;
    if (reelDraftPostId == null) return;
    final deleteReelDraftUseCase = sl<DeleteReelDraft>();
    final result = await deleteReelDraftUseCase(reelDraftPostId);
    if (!mounted) return;
    await result.fold(
      (failure) async => AppSnackbar.showError(
        failure.message ?? 'Failed to delete draft',
        context: context,
      ),
      (_) async => _submitPost(),
    );
  }

  // Future<void> _saveDraft() async {
  //   await CreatePostService.saveDraft(
  //     context: context,
  //     images: _images,
  //     videos: _videos,
  //     title: _titleController.text.trim(),
  //     caption: _captionController.text.trim(),
  //     hashtags: _hashtagController.text.trim(),
  //     selectedMusic: _selectedSong?.title,
  //     trackId: _selectedSong?.trackId,
  //     effectImage: _selectedEffect?.imagePath,
  //     effectName: _selectedEffect?.name,
  //     taggedUserIds: _taggedFriends.map((f) => f.id).toList(),
  //     isSavingNotifier: _isSavingDraftNotifier,
  //   );
  // }

  Future<void> _saveDraft() async {
    // 🔥 1. Instant redirect
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    context.go('${AppRoutes.socialNavigation}?refresh=true&t=$timestamp');

    // 🔥 2. Background save (NO loader)
    Future(() async {
      try {
        await CreatePostService.saveDraft(
          context: context,
          images: _images,
          videos: _videos,
          title: _titleController.text.trim(),
          caption: _captionController.text.trim(),
          hashtags: _hashtagController.text.trim(),
          selectedMusic: _selectedSong?.title,
          trackId: _selectedSong?.trackId,
          effectImage: _selectedEffect?.imagePath,
          effectName: _selectedEffect?.name,
          taggedUserIds: _taggedFriends.map((f) => f.id).toList(),
          isSavingNotifier: ValueNotifier(false),

          // ❌ IMPORTANT: remove loader trigger
          // isSavingNotifier: _isSavingDraftNotifier,
        );
      } catch (e) {
        debugPrint("Draft save failed: $e");
      }
    });
  }

  Future<void> _updateDraft() async {
    final id = widget.reelDraftPostId;
    if (id == null) return;
    await CreatePostService.updateDraft(
      context: context,
      reelDraftPostId: id,
      images: _images,
      videos: _videos,
      title: _titleController.text.trim(),
      caption: _captionController.text.trim(),
      hashtags: _hashtagController.text.trim(),
      selectedMusic: _selectedSong?.title,
      trackId: _selectedSong?.trackId,
      effectImage: _selectedEffect?.imagePath,
      effectName: _selectedEffect?.name,
      taggedUserIds: _taggedFriends.map((f) => f.id).toList(),
      isSavingNotifier: _isSavingDraftNotifier,
    );
  }

  Future<List<SelectedImage>> _burnTextOverlaysOnImages({
    List<SelectedImage>? images,
    List<SocialTextOverlayItem>? textOverlays,
    Size? fallbackCanvas,
    bool updateState = true,
  }) async {
    final sourceImages = List<SelectedImage>.from(images ?? _images);
    final overlays = textOverlays ?? _textOverlays;
    if (overlays.isEmpty || sourceImages.isEmpty) return sourceImages;

    final List<SelectedImage> updatedImages = [];
    final overlayCanvas =
        fallbackCanvas ?? SocialTextOverlayItem.overlayCanvasSize(context);

    for (final image in sourceImages) {
      ui.Image originalImage;
      try {
        if (!await File(image.path).exists()) {
          updatedImages.add(image);
          continue;
        }
        final bytes = await File(image.path).readAsBytes();
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        originalImage = frame.image;
      } catch (e) {
        debugPrint('_burnTextOverlaysOnImages: skip ${image.path}: $e');
        updatedImages.add(image);
        continue;
      }

      final recorder = ui.PictureRecorder();
      final drawCanvas = Canvas(recorder);

      final paint = Paint();

      /// DRAW ORIGINAL IMAGE
      drawCanvas.drawImage(originalImage, Offset.zero, paint);

      /// DRAW TEXT OVERLAYS
      for (final overlay in overlays) {
        final sourceCanvas = overlay.originalCanvasSize ?? overlayCanvas;
        final scaleX = originalImage.width / sourceCanvas.width;
        final scaleY = originalImage.height / sourceCanvas.height;
        final x = overlay.position.dx * scaleX;
        final y = overlay.position.dy * scaleY;
        final fontSize = overlay.fontSize * scaleX;
        final displayText = overlay.isUppercase
            ? overlay.text.toUpperCase()
            : overlay.text;

        final textPainter = TextPainter(
          text: TextSpan(
            text: displayText,
            style: overlay.googleTextStyle(fontSize),
          ),
          textAlign: overlay.alignment,
          textDirection: TextDirection.ltr,
        );

        textPainter.layout(maxWidth: originalImage.width * 0.85);

        if (overlay.hasBackground) {
          final paddingX = 10 * scaleX;
          final paddingY = 6 * scaleY;
          final bgRect = Rect.fromLTWH(
            x - paddingX,
            y - paddingY,
            textPainter.width + paddingX * 2,
            textPainter.height + paddingY * 2,
          );
          final bgPaint = Paint()
            ..color = overlay.backgroundColor ?? Colors.black.withOpacity(0.5);
          drawCanvas.drawRRect(
            RRect.fromRectAndRadius(bgRect, Radius.circular(12 * scaleX)),
            bgPaint,
          );
        }

        textPainter.paint(drawCanvas, Offset(x, y));
      }

      final picture = recorder.endRecording();

      final finalImage = await picture.toImage(
        originalImage.width,
        originalImage.height,
      );

      final byteData = await finalImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData == null) continue;

      final tempDir = await getTemporaryDirectory();

      final file = File(
        '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.png',
      );

      await file.writeAsBytes(byteData.buffer.asUint8List());

      updatedImages.add(SelectedImage(id: image.id, path: file.path));
    }

    if (updateState && mounted) {
      setState(() {
        _images = updatedImages;
      });
    }
    return updatedImages.isNotEmpty ? updatedImages : sourceImages;
  }

  /// Renders selected background color (and optional text) to a PNG for upload,
  /// same pattern as text posts — feed/profile use this image for the exact color.
  Future<List<SelectedImage>> _burnTextOverlaysOnAudioCoverImage({
    List<SelectedImage>? images,
    List<SocialTextOverlayItem>? textOverlays,
    Size? fallbackCanvas,
    bool updateState = true,
  }) async {
    final sourceImages = List<SelectedImage>.from(images ?? _images);
    if (!_isAudioPost) return sourceImages;

    final coverFile = await AudioPostCoverGenerator.generate(
      audioBgHex: widget.audioBg,
      textOverlays: textOverlays ?? _textOverlays,
      fallbackCanvas:
          fallbackCanvas ?? SocialTextOverlayItem.overlayCanvasSize(context),
    );
    if (coverFile == null) return sourceImages;

    final coverImage = SelectedImage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      path: coverFile.path,
    );
    final result = [coverImage];

    if (updateState && mounted) {
      setState(() {
        _images = result;
      });
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final isVoteMode =
        _selectedEffect?.id == 'vote' || widget.postMode == SocialPostMode.vote;
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 8.h,
                left: 16.w,
                right: 16.w,
                bottom: 16.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: close, title, actions
                  // Row(
                  //   children: [
                  //     GestureDetector(
                  //       onTap: () => context.pop(),
                  //       child: Container(
                  //         width: 41.w,
                  //         height: 41.h,
                  //         decoration: BoxDecoration(
                  //           color: const Color(0xFF2A2A2A),
                  //           borderRadius: BorderRadius.circular(1000.r),
                  //         ),
                  //         child: Center(
                  //           child: SvgPicture.asset(
                  //             'assets/icons/social/add_image_close.svg',
                  //             width: 24.w,
                  //             height: 24.h,
                  //             colorFilter: const ColorFilter.mode(
                  //               Colors.white,
                  //               BlendMode.srcIn,
                  //             ),
                  //             errorBuilder: (context, error, stackTrace) =>
                  //                 Icon(
                  //                   Icons.close,
                  //                   color: Colors.white,
                  //                   size: 24.w,
                  //                 ),
                  //           ),
                  //         ),
                  //       ),
                  //     ),
                  //     Expanded(
                  //       child: Text(
                  //         isVoteMode
                  //             ? 'Vote Preview'
                  //             : (widget.postToEdit != null
                  //             ? 'Update Post'
                  //             : (widget.reelDraftPostId != null
                  //             ? 'Draft Post'
                  //             : 'Create')),
                  //         style: AppTypography.bodyMedium.copyWith(
                  //           color: Colors.white,
                  //           fontWeight: FontWeight.w600,
                  //           fontSize: 18.sp,
                  //         ),
                  //         // textAlign: TextAlign.center,
                  //       ),
                  //     ),
                  //     // if (!isVoteMode)
                  //     //   Row(
                  //     //     mainAxisSize: MainAxisSize.min,
                  //     //     children: [
                  //     //       GestureDetector(
                  //     //         onTap: () async {
                  //     //           final selected = await EffectsBottomSheet.show(
                  //     //             context,
                  //     //           );
                  //     //           if (selected != null)
                  //     //             setState(
                  //     //                   () => _selectedEffect =
                  //     //               selected.id == 'none' ? null : selected,
                  //     //             );
                  //     //         },
                  //     //         child: Container(
                  //     //           width: 50.w,
                  //     //           height: 50.w,
                  //     //           decoration: BoxDecoration(
                  //     //             color: Colors.white.withOpacity(0.23),
                  //     //             borderRadius: BorderRadius.circular(14.r),
                  //     //           ),
                  //     //           child: Center(
                  //     //             child:
                  //     //             _selectedEffect != null &&
                  //     //                 _selectedEffect!.imagePath.isNotEmpty
                  //     //                 ? ClipRRect(
                  //     //               borderRadius: BorderRadius.circular(
                  //     //                 10.r,
                  //     //               ),
                  //     //               child: Image.asset(
                  //     //                 _selectedEffect!.imagePath,
                  //     //                 width: 40.w,
                  //     //                 height: 40.h,
                  //     //                 fit: BoxFit.cover,
                  //     //                 errorBuilder: (_, __, ___) => Icon(
                  //     //                   Icons.auto_awesome,
                  //     //                   color: Colors.white,
                  //     //                   size: 24.w,
                  //     //                 ),
                  //     //               ),
                  //     //             )
                  //     //                 : Icon(
                  //     //               Icons.auto_awesome,
                  //     //               color: Colors.white,
                  //     //               size: 24.w,
                  //     //             ),
                  //     //           ),
                  //     //         ),
                  //     //       ),
                  //     //       SizedBox(width: 12.w),
                  //     //       GestureDetector(
                  //     //         onTap: () async {
                  //     //           final song = await AddSongBottomSheet.show(
                  //     //             context,
                  //     //           );
                  //     //           if (song != null) {
                  //     //             setState(() => _selectedSong = song);
                  //     //           }
                  //     //         },
                  //     //         child: Container(
                  //     //           width: 50.w,
                  //     //           height: 50.w,
                  //     //           decoration: BoxDecoration(
                  //     //             color: Colors.white.withOpacity(0.23),
                  //     //             borderRadius: BorderRadius.circular(14.r),
                  //     //           ),
                  //     //           child: Center(
                  //     //             child: SvgPicture.asset(
                  //     //               'assets/icons/social/music_note.svg',
                  //     //               width: 24.w,
                  //     //               height: 24.h,
                  //     //               colorFilter: const ColorFilter.mode(
                  //     //                 Colors.white,
                  //     //                 BlendMode.srcIn,
                  //     //               ),
                  //     //               errorBuilder: (_, __, ___) => Icon(
                  //     //                 Icons.music_note,
                  //     //                 color: Colors.white,
                  //     //                 size: 24.w,
                  //     //               ),
                  //     //             ),
                  //     //           ),
                  //     //         ),
                  //     //       ),
                  //     //       SizedBox(width: 12.w),
                  //     //       GestureDetector(
                  //     //         onTap: () => _showTagFriendsBottomSheet(context),
                  //     //         child: Container(
                  //     //           width: 56.w,
                  //     //           height: 51.h,
                  //     //           decoration: BoxDecoration(
                  //     //             color: Colors.white.withOpacity(0.23),
                  //     //             borderRadius: BorderRadius.circular(14.r),
                  //     //           ),
                  //     //           child: Center(
                  //     //             child: SvgPicture.asset(
                  //     //               'assets/icons/social/add_user_icon.svg',
                  //     //               width: 24.w,
                  //     //               height: 24.h,
                  //     //               colorFilter: const ColorFilter.mode(
                  //     //                 Colors.white,
                  //     //                 BlendMode.srcIn,
                  //     //               ),
                  //     //               errorBuilder: (_, __, ___) => Icon(
                  //     //                 Icons.person_add,
                  //     //                 color: Colors.white,
                  //     //                 size: 24.w,
                  //     //               ),
                  //     //             ),
                  //     //           ),
                  //     //         ),
                  //     //       ),
                  //     //     ],
                  //     //   )
                  //     // else
                  //     //   SizedBox(width: 41.w),
                  //     if (!isVoteMode)
                  //       Padding(
                  //         padding: const EdgeInsets.only(right: 18.0,top: 0),
                  //         child: GestureDetector(
                  //           onTap: () async {
                  //             final song = await AddSongBottomSheet.show(context);
                  //             if (song != null) {
                  //               setState(() => _selectedSong = song);
                  //             }
                  //           },
                  //           child: Container(
                  //             width: 50.w,
                  //             height: 50.w,
                  //             // margin: EdgeInsets.only(bottom: 7.h),
                  //             decoration: BoxDecoration(
                  //               color: Colors.black.withOpacity(0.4),
                  //               borderRadius: BorderRadius.circular(14.r),
                  //             ),
                  //             child: Center(
                  //               child: SvgPicture.asset(
                  //                 _musicIconPath,
                  //                 width: 24.w,
                  //                 height: 24.h,
                  //                 colorFilter: const ColorFilter.mode(
                  //                   Colors.white,
                  //                   BlendMode.srcIn,
                  //                 ),
                  //               ),
                  //             ),
                  //           ),
                  //         ),
                  //       )
                  //
                  //
                  //
                  //     else
                  //       SizedBox(width: 41.w),
                  //   ],
                  // ),
                  if (_selectedSong != null) ...[
                    SizedBox(height: 8.h),
                    Center(
                      child: CreatePostMusicPlayerBar(
                        trackTitle: _selectedSong!.title,
                        songImage: _selectedSong!.albumArtUrl,
                        onClose: _removeMusic,
                      ),
                    ),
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
                  SizedBox(height: 16.h),
                  if (isVoteMode) ...[
                    // Vote Preview - Figma layout: image on top, then Ask a question, Options, buttons
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image preview area
                        Container(
                          width: double.infinity,
                          height: 280.h,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: AppColors.dashboardPink.withOpacity(0.5),
                              width: 2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18.r),
                            child: _images.isNotEmpty
                                ? (_images.first.path.startsWith('http')
                                      ? Image.network(
                                          _images.first.path,
                                          fit: BoxFit.cover,
                                        )
                                      : Image.file(
                                          File(_images.first.path),
                                          fit: BoxFit.cover,
                                        ))
                                : (_videos.isNotEmpty
                                      ? Container(
                                          color: Colors.black,
                                          child: const Center(
                                            child: Icon(
                                              Icons.play_circle_fill,
                                              color: Colors.white,
                                              size: 64,
                                            ),
                                          ),
                                        )
                                      : Container(color: Colors.black)),
                          ),
                        ),
                        SizedBox(height: 20.h),
                        // Ask a question - Figma: label + input "enter your question"
                        Text(
                          'Ask a question',
                          style: AppTypography.bodyMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 14.sp,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 14.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2A2A2A),
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          child: TextField(
                            controller: _voteQuestionController,
                            style: AppTypography.bodyMedium.copyWith(
                              color: Colors.white,
                              fontSize: 14.sp,
                            ),
                            decoration: InputDecoration(
                              hintText: 'enter your question',
                              hintStyle: AppTypography.bodyMedium.copyWith(
                                color: const Color(0xFFA4A4A4),
                                fontSize: 14.sp,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              isDense: true,
                            ),
                            onChanged: _onVoteQuestionChanged,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        // Options - Figma: label + inputs with "Add" placeholder
                        Text(
                          'Options',
                          style: AppTypography.bodyMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 14.sp,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        ..._voteOptionControllers.asMap().entries.map((entry) {
                          final index = entry.key;
                          final controller = entry.value;
                          return Padding(
                            padding: EdgeInsets.only(bottom: 10.h),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 14.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF2A2A2A),
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    child: TextField(
                                      controller: controller,
                                      style: AppTypography.bodyMedium.copyWith(
                                        color: Colors.white,
                                        fontSize: 14.sp,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Add',
                                        hintStyle: AppTypography.bodyMedium
                                            .copyWith(
                                              color: const Color(0xFFA4A4A4),
                                              fontSize: 14.sp,
                                            ),
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        contentPadding: EdgeInsets.zero,
                                        isDense: true,
                                      ),
                                      onChanged: (_) => setState(() {}),
                                    ),
                                  ),
                                ),
                                if (_voteOptionControllers.length > 2)
                                  Padding(
                                    padding: EdgeInsets.only(left: 8.w),
                                    child: GestureDetector(
                                      onTap: () => _removeVoteOption(index),
                                      child: Icon(
                                        Icons.remove_circle_outline,
                                        color: Colors.white54,
                                        size: 24.w,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }),
                        if (_voteOptionControllers.length < 5)
                          TextButton.icon(
                            onPressed: _addVoteOption,
                            icon: Icon(
                              Icons.add,
                              color: AppColors.dashboardPink,
                              size: 18.w,
                            ),
                            label: Text(
                              'Add Option',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.dashboardPink,
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        SizedBox(height: 24.h),
                      ],
                    ),
                  ] else ...[
                    // Media preview
                    // Container(
                    //   width: double.infinity,
                    //   height: 320.h,
                    //   decoration: BoxDecoration(
                    //     color: const Color(0xFF1A1A1A),
                    //     borderRadius: BorderRadius.circular(20.r),
                    //     border: Border.all(
                    //       color: AppColors.dashboardPink.withOpacity(0.3),
                    //       width: 1.5,
                    //     ),
                    //   ),
                    //   child: ClipRRect(
                    //     borderRadius: BorderRadius.circular(18.r),
                    //     child: _buildMainPreviewContent(),
                    //   ),
                    // ),
                    Container(
                      width: double.infinity,
                      height: 320.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1A),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: AppColors.dashboardPink.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18.r),
                        child: _buildMainPreviewContent(),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    CreatePostMediaSection(
                      images: _images,
                      videos: _videos,
                      onRemoveImage: _removeImage,
                      onRemoveVideo: _removeVideo,
                      onAddMore: _addMoreImages,
                      maxMedia: 5,
                      selectedMediaIndex: _selectedMediaIndex,
                      textOverlays: _textOverlays,
                      onMediaSelected: (index, isVideo) {
                        setState(() => _selectedMediaIndex = index);
                        if (isVideo && index < _videos.length) {
                          _initPreviewVideo(_videos[index].path);
                        } else {
                          _disposePreviewVideo();
                        }
                      },
                    ),

                    // if (_videos.isNotEmpty &&
                    //     _selectedMediaIndex < _videos.length &&
                    //     !_videos[_selectedMediaIndex].path
                    //         .contains('video_overlay_')) ...[
                    //   SizedBox(height: 10.h),
                    //   GestureDetector(
                    //     onTap: () {
                    //       final i = _selectedMediaIndex;
                    //       _setSkipCompositedOverlayForVideoAt(
                    //         i,
                    //         !_videos[i].skipCompositedTextOverlay,
                    //       );
                    //     },
                    //     child: Row(
                    //       crossAxisAlignment: CrossAxisAlignment.start,
                    //       children: [
                    //         AnimatedContainer(
                    //           duration: const Duration(milliseconds: 200),
                    //           width: 22.w,
                    //           height: 22.w,
                    //           margin: EdgeInsets.only(top: 2.h),
                    //           decoration: BoxDecoration(
                    //             color: _videos[_selectedMediaIndex]
                    //                     .skipCompositedTextOverlay
                    //                 ? const Color(0xFF7B61FF)
                    //                 : Colors.transparent,
                    //             borderRadius: BorderRadius.circular(6.r),
                    //             border: Border.all(
                    //               color: _videos[_selectedMediaIndex]
                    //                       .skipCompositedTextOverlay
                    //                   ? const Color(0xFF7B61FF)
                    //                   : Colors.white54,
                    //               width: 1.5,
                    //             ),
                    //           ),
                    //           child:
                    //               _videos[_selectedMediaIndex]
                    //                       .skipCompositedTextOverlay
                    //                   ? Icon(Icons.check,
                    //                       color: Colors.white, size: 16.w)
                    //                   : null,
                    //         ),
                    //         SizedBox(width: 10.w),
                    //         Expanded(
                    //           child: Text(
                    //             'Text is already in this video (no extra overlay)',
                    //             style: GoogleFonts.poppins(
                    //               fontSize: 12.sp,
                    //               fontWeight: FontWeight.w500,
                    //               color: Colors.white70,
                    //               height: 1.35,
                    //             ),
                    //           ),
                    //         ),
                    //       ],
                    //     ),
                    //   ),
                    // ],
                  ],
                  SizedBox(height: 24.h),
                  // Form fields matching Figma: Add Location, Title, Caption, Hashtag, Mention, Link, Privacy, More options, Share to
                  _buildCreatePostFormFields(),
                  SizedBox(height: 80.h),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          left: 16.w,
          right: 16.w,
          bottom: MediaQuery.of(context).padding.bottom + 12.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 5.h),

            _buildTermsCheckbox(),

            SizedBox(height: 12.h),
            ValueListenableBuilder<bool>(
              valueListenable: _isPostingNotifier,
              builder: (context, isPosting, _) => ValueListenableBuilder<bool>(
                valueListenable: _isSavingDraftNotifier,
                builder: (context, isSaving, _) =>
                    CreatePostBottomSheet.buildButtonsRow(
                      isPosting: isPosting,
                      isSaving: isSaving,
                      isEditMode: widget.postToEdit != null,
                      isDraftEditMode: widget.reelDraftPostId != null,
                      // onPost: _onPost,
                      onPost: _showPostOptionsBottomSheet,
                      isVoteMode: isVoteMode,
                      onSaveDraft:
                          widget.postToEdit == null &&
                              widget.reelDraftPostId == null
                          ? _saveDraft
                          : null,
                      onUpdateDraft: widget.reelDraftPostId != null
                          ? _updateDraft
                          : null,
                      onClose: () => context.pop(),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
