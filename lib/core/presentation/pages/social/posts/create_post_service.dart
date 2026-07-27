import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/error/failures.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/constants/toast_messages.dart';
import 'package:mr_amani_customer_app/core/services/permission_helper.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/audio_post_utils.dart';
import 'package:mr_amani_customer_app/core/utils/upload_notification_service.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/entities/uploaded_file.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/usecases/upload_file.dart';
import 'package:mr_amani_customer_app/features/reel_draft/data/models/reel_draft_model.dart';
import 'package:mr_amani_customer_app/features/reel_draft/domain/usecases/create_reel_draft.dart';
import 'package:mr_amani_customer_app/features/reel_draft/domain/usecases/update_reel_draft.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/models/social_create_models.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/create_reel_request_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/repositories/social_reel_repository.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/usecases/create_reel.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/usecases/create_story.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/usecases/update_reel.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/utils/create_reel_text_helper.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

class CreatePostService {
  static Map<String, dynamic>? _tiktokOptionsForShareTo(List<String>? shareTo) {
    if (shareTo == null || !shareTo.any((e) => e.toLowerCase() == 'tiktok')) {
      return null;
    }
    return ApiEndpoints.defaultTiktokOptions();
  }

  static String? _songImageForAudioPost(String? audioBg) {
    if (audioBg == null || audioBg.trim().isEmpty) return null;
    return AudioPostUtils.normalizeHexColor(audioBg) ?? audioBg.trim();
  }

  static String? _postTypeForReel({
    required bool isAudioPost,
    required List<String> videoUrls,
    required List<String> imageUrls,
  }) {
    if (isAudioPost) return 'Audio';
    if (videoUrls.isNotEmpty) {
      return imageUrls.isNotEmpty ? 'Mixed' : 'Video';
    }
    if (imageUrls.isNotEmpty) return 'Image';
    return null;
  }

  /// Builds GeoJSON Point for location. Uses coordinates when available.
  /// Includes address for display when backend supports it.
  static Future<Map<String, dynamic>?> _buildLocationGeoJson(
    String? location,
    double? locationLat,
    double? locationLng,
  ) async {
    if (location == null || location.isEmpty) return null;
    if (locationLat == null || locationLng == null) return null;
    if (!await PermissionHelper.instance.isLocationPermissionAllowed()) {
      return null;
    }
    final lng = locationLng;
    final lat = locationLat;
    return {
      'type': 'Point',
      'coordinates': [lng, lat],
      if (location.trim().isNotEmpty) 'address': location.trim(),
    };
  }

  /// Helper method to upload an asset image by loading it as bytes and writing to temp file
  static Future<Either<Failure, String>> _uploadAssetImage(
    String assetPath,
    UploadFile uploadFileUseCase, {
    void Function(int percent)? onProgress,
  }) async {
    try {
      // Load asset bytes
      final ByteData assetData = await rootBundle.load(assetPath);
      final Uint8List bytes = assetData.buffer.asUint8List();

      // Create temporary file
      final tempDir = Directory.systemTemp;
      final tempFile = File(
        '${tempDir.path}/effect_${DateTime.now().millisecondsSinceEpoch}_${assetPath.split('/').last}',
      );
      await tempFile.writeAsBytes(bytes);

      // Upload the temp file
      final uploadResult = await uploadFileUseCase(
        tempFile.path,
        onProgress: onProgress,
      );

      // Delete temp file after upload
      try {
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      } catch (_) {
        // Ignore cleanup errors
      }

      return uploadResult.fold(
        (failure) => Left(failure),
        (uploadedFile) => Right(uploadedFile.url),
      );
    } catch (e) {
      return Left(
        ServerFailure(message: 'Failed to load asset image: ${e.toString()}'),
      );
    }
  }

  /// Extracts the first frame from [videoPath], uploads it, and returns its URL.
  static Future<Either<Failure, String>> _uploadVideoCoverImage(
    String videoPath,
    UploadFile uploadFileUseCase, {
    void Function(int percent)? onProgress,
  }) async {
    Directory? tempDirectory;
    try {
      tempDirectory = await Directory.systemTemp.createTemp(
        'reel_video_cover_',
      );
      final thumbnailPath = await VideoThumbnail.thumbnailFile(
        video: videoPath,
        thumbnailPath: tempDirectory.path,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 1080,
        quality: 85,
        timeMs: 0,
      );

      if (thumbnailPath == null || thumbnailPath.isEmpty) {
        return const Left(
          ServerFailure(message: 'Could not extract the video cover image.'),
        );
      }

      final thumbnailFile = File(thumbnailPath);
      if (!await thumbnailFile.exists()) {
        return const Left(
          ServerFailure(message: 'The generated video cover image is missing.'),
        );
      }

      final uploadResult = await uploadFileUseCase(
        thumbnailFile.path,
        onProgress: onProgress,
      );
      return uploadResult.fold(
        (failure) => Left(failure),
        (uploadedFile) => Right(uploadedFile.url),
      );
    } catch (error) {
      return Left(
        ServerFailure(
          message: 'Failed to create the video cover image: $error',
        ),
      );
    } finally {
      try {
        if (tempDirectory != null && await tempDirectory.exists()) {
          await tempDirectory.delete(recursive: true);
        }
      } catch (_) {
        // Ignore temporary thumbnail cleanup errors.
      }
    }
  }

  /// Create a placeholder mood card image for emotion-only posts
  static Future<String?> _createEmotionPlaceholderImage(
    String? emotionTag,
  ) async {
    try {
      const int width = 1080;
      const int height = 1080;
      final img.Image baseImage = img.Image(width: width, height: height);
      // Mood-based solid color (warm for happy, muted for sad, etc.)
      final isHappy = emotionTag == 'happy';
      final isSad = emotionTag == 'sad';
      final isCalm = emotionTag == 'neutral';
      int r = 17, g = 17, b = 17;
      if (isHappy) {
        r = 255;
        g = 100;
        b = 130;
      } else if (isSad) {
        r = 50;
        g = 50;
        b = 70;
      } else if (isCalm) {
        r = 80;
        g = 120;
        b = 140;
      } else {
        r = 60;
        g = 60;
        b = 80; // mixed - muted
      }
      img.fill(baseImage, color: img.ColorRgba8(r, g, b, 255));
      final bytes = img.encodePng(baseImage);
      final path =
          '${Directory.systemTemp.path}/emotion_placeholder_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(path);
      await file.writeAsBytes(bytes);
      return path;
    } catch (e) {
      print('Error creating emotion placeholder: $e');
      return null;
    }
  }

  // /// Submits a post with the provided media and content
  // static Future<void> submitPost({
  //   required BuildContext context,
  //   required List<SelectedImage> images,
  //   List<SelectedVideo> videos = const [],
  //   required String caption,
  //   required String hashtags,
  //   String? selectedMusic,
  //   String? trackId,
  //   String? songImage,
  //   String? effectImage,
  //   String? effectName,
  //   List<String>? taggedUserIds,
  //   // required ValueNotifier<bool> isPostingNotifier,
  //   bool? voteEnabled,
  //   List<String>? voteOptions,
  //   String? voteExpiry,
  //   ContentType? contentType,
  //   String? title,
  //   String? challengeEffectName,
  //   String? emotionTag,
  //   String? moodBackground,
  //   String? emotionVisibility,
  //   String? audioPath,
  //   String? audioBg,
  //   String? location,
  //   double? locationLat,
  //   double? locationLng,
  //   String? link,
  //   bool isVisibility = true,
  //   String? textPostContent,
  //   String? policies,
  //   bool allowComments = true,
  //   bool allowReuseOfContent = true,
  //   bool contentDisclosureAds = false,
  //   String? alternativeText,
  //   bool aiGeneratedContent = false,
  //   bool identifySimilarProducts = false,
  //   bool allowVisualSearch = true,
  //   bool saveToDevice = false,
  //   bool saveWithWatermark = false,
  //   String audienceControl = 'public',
  // }) async {
  //   // if (isPostingNotifier.value) return;
  //
  //   final isEmotionPost = contentType == ContentType.emotions;
  //   final isTextPost = contentType == ContentType.text;
  //
  //   // Frontend validation: require at least one image or video (except emotion-only or text-only posts)
  //   if (images.isEmpty && videos.isEmpty && !isEmotionPost && !isTextPost) {
  //     AppSnackbar.showError('Please select at least one image or a video.');
  //     return;
  //   }
  //
  //   final trimmedCaption = caption.trim();
  //   // isPostingNotifier.value = true;
  //
  //   if (context.mounted) {
  //     UploadNotificationService.show(message: 'Uploading post...');
  //   }
  //
  //   try {
  //     // Combine caption and hashtags into description
  //     final description = [
  //       trimmedCaption,
  //       hashtags,
  //     ].where((element) => element.isNotEmpty).join('\n');
  //
  //     // Use original images (no overlay processing)
  //     final List<SelectedImage> processedImages = List.from(images);
  //
  //     // For text-only posts, images should already contain the generated cover
  //     // (from social_create_page). No extra processing needed.
  //     // For emotion-only posts with no media, use a placeholder mood card image
  //     if (isEmotionPost && processedImages.isEmpty && videos.isEmpty) {
  //       final placeholderPath = await _createEmotionPlaceholderImage(
  //         emotionTag,
  //       );
  //       if (placeholderPath != null) {
  //         processedImages.add(
  //           SelectedImage(
  //             id: DateTime.now().millisecondsSinceEpoch.toString(),
  //             path: placeholderPath,
  //           ),
  //         );
  //       } else {
  //         // isPostingNotifier.value = false;
  //         AppSnackbar.showError(
  //           'Could not create mood card. Please try again.',
  //         );
  //         return;
  //       }
  //     }
  //
  //     print('Processed images count: ${processedImages.length}');
  //     print('=== IMAGE PROCESSING COMPLETE ===');
  //
  //     // Use upload API to get media URLs
  //     final uploadFileUseCase = sl<UploadFile>();
  //     bool hasError = false;
  //
  //     // Count total uploads for progress
  //     int totalUploads = processedImages.length + videos.length;
  //     if (audioPath != null && audioPath.isNotEmpty) totalUploads++;
  //     if (effectImage != null &&
  //         effectImage.isNotEmpty &&
  //         !effectImage.startsWith('http')) totalUploads++;
  //     totalUploads = totalUploads > 0 ? totalUploads : 1;
  //
  //     int completedUploads = 0;
  //     void updateProgress(int filePercent) {
  //       final overall = ((completedUploads + filePercent / 100) / totalUploads * 100).round().clamp(0, 99);
  //       UploadNotificationService.updateProgress(overall);
  //     }
  //
  //     // 1. Upload audio file for audio posts (to get audioUrl)
  //     String? audioUrl;
  //     if (audioPath != null && audioPath.isNotEmpty) {
  //       if (UploadNotificationService.isCancelled) {
  //         hasError = true;
  //       } else {
  //         final audioFile = File(audioPath);
  //         if (await audioFile.exists()) {
  //           final Either<Failure, UploadedFile> audioUploadResult =
  //               await uploadFileUseCase(
  //             audioPath,
  //             onProgress: (p) => updateProgress(p),
  //           );
  //           audioUploadResult.fold(
  //             (failure) {
  //               AppSnackbar.showError(
  //                 failure.message ?? 'Failed to upload audio. Please try again.',
  //               );
  //               hasError = true;
  //             },
  //             (uploadedFile) {
  //               audioUrl = uploadedFile.url;
  //               completedUploads++;
  //             },
  //           );
  //           if (hasError) return;
  //         }
  //       }
  //     }
  //     if (hasError) return;
  //
  //     // 2. Upload all images
  //     final List<String> imageUrls = [];
  //
  //     print(
  //       'Starting image upload - uploading ${processedImages.length} images',
  //     );
  //     for (final image in processedImages) {
  //       if (UploadNotificationService.isCancelled) {
  //         hasError = true;
  //         break;
  //       }
  //       print('Uploading: ${image.path}');
  //       final Either<Failure, UploadedFile> uploadResult =
  //           await uploadFileUseCase(
  //         image.path,
  //         onProgress: (p) => updateProgress(p),
  //       );
  //
  //       uploadResult.fold(
  //         (failure) {
  //           final message =
  //               failure.message ?? 'Failed to upload image. Please try again.';
  //           AppSnackbar.showError(message);
  //           hasError = true;
  //         },
  //         (uploadedFile) {
  //           imageUrls.add(uploadedFile.url);
  //           completedUploads++;
  //         },
  //       );
  //
  //       if (hasError) break;
  //     }
  //
  //     if (hasError) return;
  //
  //     // 2. Upload all videos (FIXED)
  //     final List<String> videoUrls = []; // List to store uploaded video URLs
  //
  //     if (videos.isNotEmpty) {
  //       for (final video in videos) {
  //         if (UploadNotificationService.isCancelled) {
  //           hasError = true;
  //           break;
  //         }
  //         final Either<Failure, UploadedFile> uploadResult =
  //             await uploadFileUseCase(
  //           video.path,
  //           onProgress: (p) => updateProgress(p),
  //         );
  //
  //         uploadResult.fold(
  //           (failure) {
  //             final message =
  //                 failure.message ??
  //                 'Failed to upload video. Please try again.';
  //             AppSnackbar.showError(message);
  //             hasError = true;
  //           },
  //           (uploadedFile) {
  //             videoUrls.add(uploadedFile.url);
  //             completedUploads++;
  //           },
  //         );
  //
  //         if (hasError) break;
  //       }
  //     }
  //
  //     if (hasError) return;
  //
  //     // 3. Upload effect image if provided
  //     String? effectImageUrl = effectImage;
  //     if (effectImage != null && effectImage.isNotEmpty) {
  //       if (effectImage.startsWith('http')) {
  //         // Already a URL, use as-is
  //         effectImageUrl = effectImage;
  //       } else if (effectImage.startsWith('assets/')) {
  //         // Asset path - load from bundle and upload
  //         if (UploadNotificationService.isCancelled) {
  //           hasError = true;
  //         } else {
  //           final uploadResult = await _uploadAssetImage(
  //             effectImage,
  //             uploadFileUseCase,
  //             onProgress: (p) => updateProgress(p),
  //           );
  //
  //           uploadResult.fold(
  //             (failure) {
  //               final message =
  //                   failure.message ??
  //                   'Failed to upload effect image. Please try again.';
  //               AppSnackbar.showError(message);
  //               hasError = true;
  //             },
  //             (url) {
  //               effectImageUrl = url;
  //               completedUploads++;
  //             },
  //           );
  //         }
  //         if (hasError) return;
  //       } else {
  //         // Local file path, need to upload
  //         if (UploadNotificationService.isCancelled) {
  //           hasError = true;
  //         } else {
  //           final Either<Failure, UploadedFile> uploadResult =
  //               await uploadFileUseCase(
  //             effectImage,
  //             onProgress: (p) => updateProgress(p),
  //           );
  //
  //           uploadResult.fold(
  //             (failure) {
  //               final message =
  //                   failure.message ??
  //                   'Failed to upload effect image. Please try again.';
  //               AppSnackbar.showError(message);
  //               hasError = true;
  //             },
  //             (uploadedFile) {
  //               effectImageUrl = uploadedFile.url;
  //               completedUploads++;
  //             },
  //           );
  //         }
  //         if (hasError) return;
  //       }
  //     }
  //
  //     if (UploadNotificationService.isCancelled) {
  //       hasError = true;
  //     }
  //     if (hasError) return;
  //
  //     // Determine cover image (Prioritize Image > First Video > Empty)
  //     final String coverImage = imageUrls.isNotEmpty
  //         ? imageUrls.first
  //         : (videoUrls.isNotEmpty ? videoUrls.first : '');
  //
  //     // Determine if effect is applied
  //     final bool isEffectApplied =
  //         effectImageUrl != null && effectImageUrl!.isNotEmpty;
  //
  //     final createReelUseCase = sl<CreateReel>();
  //
  //     // Use emotion emoji when posting an emotion post
  //     final String? safeEmotionTag = emotionTag;
  //     final bool hasEmotionTag =
  //         contentType == ContentType.emotions &&
  //             safeEmotionTag != null &&
  //             safeEmotionTag.isNotEmpty;
  //     final String emojiForPost =
  //         hasEmotionTag ? (emotionTagToEmoji[safeEmotionTag] ?? '😊') : '😊';
  //
  //     String postTitle = title ??
  //         (trimmedCaption.isNotEmpty
  //             ? trimmedCaption
  //             : (hasEmotionTag
  //                 ? 'Feeling ${safeEmotionTag[0].toUpperCase()}${safeEmotionTag.substring(1)}'
  //                 : ''));
  //     if (postTitle.isEmpty &&
  //         textPostContent != null &&
  //         contentType == ContentType.text) {
  //       try {
  //         final decoded = (jsonDecode(textPostContent) as List<dynamic>);
  //         if (decoded.isNotEmpty &&
  //             decoded.first is Map &&
  //             (decoded.first as Map)['text'] != null) {
  //           postTitle =
  //               ((decoded.first as Map)['text'] as String?)?.trim() ?? 'Text post';
  //         }
  //       } catch (_) {}
  //       if (postTitle.isEmpty) postTitle = 'Text post';
  //     }
  //     // For audio posts: use Songs=audioUrl, SongImage=bgColorHex
  //     final songsParam = audioUrl ?? selectedMusic;
  //     final songImageParam = audioBg ?? songImage;
  //
  //     final params = CreateReelParams(
  //       title: postTitle,
  //       description: description.isNotEmpty ? description : '',
  //       image: imageUrls,
  //       emoji: emojiForPost,
  //       videoUrl: videoUrls,
  //       coverImage: coverImage,
  //       status: true,
  //       reelType: 'Post',
  //       songs: songsParam,
  //       trackId: trackId,
  //       songImage: songImageParam,
  //       caption: trimmedCaption.isNotEmpty ? trimmedCaption : null,
  //       hashtag: hashtags.isNotEmpty ? hashtags : null,
  //       tagged: taggedUserIds,
  //       effectImage: effectImageUrl,
  //       effectName: effectName,
  //       isEffectApplied: isEffectApplied,
  //       voteEnabled: voteEnabled,
  //       voteOptions: voteOptions,
  //       voteExpiry: voteExpiry,
  //       contentType: contentType,
  //       challengeEffectName: challengeEffectName,
  //       emotionTag: emotionTag,
  //       moodBackground: moodBackground,
  //       location: _buildLocationGeoJson(location, locationLat, locationLng),
  //       link: link ?? '',
  //       isVisibility: isVisibility,
  //       textPostContent: textPostContent,
  //       policies: policies,
  //       allowComments: allowComments,
  //       allowReuseOfContent: allowReuseOfContent,
  //       contentDisclosureAds: contentDisclosureAds,
  //       alternativeText: alternativeText,
  //       aiGeneratedContent: aiGeneratedContent,
  //       identifySimilarProducts: identifySimilarProducts,
  //       allowVisualSearch: allowVisualSearch,
  //       saveToDevice: saveToDevice,
  //       saveWithWatermark: saveWithWatermark,
  //       audienceControl: audienceControl,
  //     );
  //
  //     final Either<Failure, Unit> createResult = await createReelUseCase(
  //       params,
  //     );
  //
  //     createResult.fold(
  //       (failure) {
  //         String message;
  //         if (failure is ValidationFailure) {
  //           // Handle validation errors with user-friendly messages
  //           final validationFailure = failure;
  //           if (validationFailure.hasFieldError('title')) {
  //             message = 'Please add a title to your post';
  //           } else if (validationFailure.hasFieldError('description')) {
  //             message = 'Please add a description to your post';
  //           } else {
  //             // Use the first validation error message or fallback
  //             message = validationFailure.getAllMessages();
  //             if (message.isEmpty || message == 'Validation error occurred') {
  //               message = 'Please check your post details and try again';
  //             }
  //           }
  //         } else {
  //           message =
  //               failure.message ?? 'Failed to create post. Please try again.';
  //         }
  //         AppSnackbar.showError(message);
  //       },
  //       (_) {
  //         if (context.mounted) {
  //           UploadNotificationService.dismissSuccess(
  //             message: ToastMessages.postPublished,
  //           );
  //         }
  //         if (context.mounted) {
  //           // Clear all pages and go to dashboard with refresh
  //           // Add timestamp to force widget rebuild and ensure refresh is triggered
  //           final timestamp = DateTime.now().millisecondsSinceEpoch;
  //           context.go(
  //             '${AppRoutes.socialNavigation}?refresh=true&t=$timestamp',
  //           );
  //         }
  //       },
  //     );
  //   } finally {
  //     if (context.mounted) {
  //       UploadNotificationService.dismiss();
  //       // isPostingNotifier.value = false;
  //
  //     }
  //   }
  // }

  /// Submits a post with the provided media and content
  static Future<void> submitPost({
    required BuildContext context,
    required List<SelectedImage> images,
    List<SelectedVideo> videos = const [],
    required String caption,
    required String hashtags,
    List<String>? shareTo,
    String? selectedMusic,
    String? trackId,
    String? songImage,
    String? effectImage,
    String? effectName,
    List<String>? taggedUserIds,
    List<Object>? businessTags,
    // required ValueNotifier<bool> isPostingNotifier,
    bool? voteEnabled,
    List<String>? voteOptions,
    String? voteExpiry,
    ContentType? contentType,
    String? title,
    String? challengeEffectName,
    String? emotionTag,
    String? moodBackground,
    String? emotionVisibility,
    String? audioPath,
    String? audioBg,
    String? location,
    double? locationLat,
    double? locationLng,
    String? link,
    bool isVisibility = true,
    String? textPostContent,
    String? policies,
    bool allowComments = true,
    bool allowReuseOfContent = true,
    bool contentDisclosureAds = false,
    String? alternativeText,
    bool aiGeneratedContent = false,
    bool identifySimilarProducts = false,
    bool allowVisualSearch = true,
    bool saveToDevice = false,
    bool saveWithWatermark = false,
    String audienceControl = 'public',
  }) async {
    final isEmotionPost = contentType == ContentType.emotions;
    final isTextPost = contentType == ContentType.text;
    final isAudioPost = audioPath != null && audioPath.isNotEmpty;

    // Frontend validation: require at least one image or video (except emotion-only, text-only, or audio-only posts)
    if (images.isEmpty &&
        videos.isEmpty &&
        !isEmotionPost &&
        !isTextPost &&
        !isAudioPost) {
      AppSnackbar.showError('Please select at least one image or a video.');
      return;
    }

    final trimmedCaption = caption.trim();
    final trimmedTitle = title?.trim() ?? '';
    final trimmedHashtags = hashtags.trim();
    final description = CreateReelTextHelper.buildDescription(
      title: trimmedTitle,
      caption: trimmedCaption,
      hashtags: trimmedHashtags,
      voteQuestion: voteEnabled == true ? trimmedTitle : null,
      emotionTag: emotionTag,
      textPostContent: textPostContent,
    );
    final validationError = CreateReelTextHelper.validateForCreate(
      description: description,
      explicitTitle: trimmedTitle,
      caption: trimmedCaption,
    );
    if (validationError != null) {
      AppSnackbar.showError(validationError);
      return;
    }

    UploadNotificationService.show(
      message: 'Uploading post...',
      onCancel: () {
        UploadNotificationService.cancel();
      },
    );

    try {
      // Copy original images
      final List<SelectedImage> processedImages = List.from(images);

      // For emotion-only posts with no media, use placeholder
      if (isEmotionPost && processedImages.isEmpty && videos.isEmpty) {
        final placeholderPath = await _createEmotionPlaceholderImage(
          emotionTag,
        );
        if (placeholderPath != null) {
          processedImages.add(
            SelectedImage(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              path: placeholderPath,
            ),
          );
        } else {
          AppSnackbar.showError(
            'Could not create mood card. Please try again.',
          );
          return;
        }
      }

      print('Processed images count: ${processedImages.length}');
      print('=== IMAGE PROCESSING COMPLETE ===');

      final uploadFileUseCase = sl<UploadFile>();
      bool hasError = false;

      // Audio posts upload the recording only — not the local FFmpeg preview video.
      final videosForUpload = isAudioPost
          ? <SelectedVideo>[]
          : List<SelectedVideo>.from(videos);

      // Count total uploads for progress
      int totalUploads = processedImages.length + videosForUpload.length;
      if (videosForUpload.isNotEmpty) totalUploads++;
      if (isAudioPost) totalUploads++;
      if (effectImage != null &&
          effectImage.isNotEmpty &&
          !effectImage.startsWith('http')) {
        totalUploads++;
      }
      totalUploads = totalUploads > 0 ? totalUploads : 1;

      int completedUploads = 0;
      void updateProgress(int filePercent) {
        final overall =
            ((completedUploads + filePercent / 100) / totalUploads * 100)
                .round()
                .clamp(0, 99);
        UploadNotificationService.updateProgress(overall);
      }

      // --------------------- 1. AUDIO UPLOAD ---------------------
      String? audioUrl;
      if (audioPath != null && audioPath.isNotEmpty) {
        // if (UploadNotificationService.isCancelled) {
        //   hasError = true;
        // }
        if (UploadNotificationService.isCancelled) {
          UploadNotificationService.dismiss();
          return;
        } else {
          final audioFile = File(audioPath);
          if (await audioFile.exists()) {
            final Either<Failure, UploadedFile> audioUploadResult =
                await uploadFileUseCase(
                  audioPath,
                  onProgress: (p) => updateProgress(p),
                );

            audioUploadResult.fold(
              (failure) {
                AppSnackbar.showError(
                  failure.message ??
                      'Failed to upload audio. Please try again.',
                );
                hasError = true;
              },
              (uploadedFile) {
                audioUrl = uploadedFile.url;
                completedUploads++;
              },
            );
            if (hasError) return;
          }
        }
      }
      if (hasError) return;

      // --------------------- 2. IMAGE UPLOAD ---------------------
      final List<String> imageUrls = [];
      print('Starting image upload - ${processedImages.length} images');
      // for (final image in processedImages) {
      //   // Pause functionality
      //   while (UploadNotificationService.isPaused) {
      //     await Future.delayed(const Duration(milliseconds: 200));
      //   }
      //   if (UploadNotificationService.isCancelled) {
      //     UploadNotificationService.dismiss();
      //     return;
      //   }
      //   // if (UploadNotificationService.isCancelled) return;
      //
      //   final Either<Failure, UploadedFile> uploadResult =
      //   await uploadFileUseCase(image.path,
      //   //     onProgress: (p) {
      //   //   final overall =
      //   //   ((completedUploads + p / 100) / totalUploads * 100).round().clamp(0, 99);
      //   //   UploadNotificationService.updateProgress(overall);
      //   // }
      //     onProgress: (p) => updateProgress(p),
      //
      //   );
      //
      //   uploadResult.fold(
      //         (failure) {
      //       final message =
      //           failure.message ?? 'Failed to upload image. Please try again.';
      //       AppSnackbar.showError(message);
      //       hasError = true;
      //     },
      //         (uploadedFile) {
      //       imageUrls.add(uploadedFile.url);
      //       completedUploads++;
      //     },
      //   );
      //
      //   if (hasError) break;
      // }
      for (final image in processedImages) {
        /// ✅ PAUSE
        while (UploadNotificationService.isPaused) {
          await Future.delayed(const Duration(milliseconds: 200));
        }

        /// ✅ CANCEL HARD STOP
        if (UploadNotificationService.isCancelled) {
          UploadNotificationService.dismiss();
          throw Exception("Upload Cancelled");
        }

        if (image.path.startsWith('http')) {
          imageUrls.add(image.path);
          completedUploads++;
          continue;
        }

        final Either<Failure, UploadedFile> uploadResult =
            await uploadFileUseCase(
              image.path,
              onProgress: (p) {
                final overall =
                    ((completedUploads + p / 100) / totalUploads * 100)
                        .round()
                        .clamp(0, 99);

                UploadNotificationService.updateProgress(overall);
              },
            );

        uploadResult.fold(
          (failure) {
            AppSnackbar.showError(failure.message ?? 'Failed to upload image');
            hasError = true;
          },
          (uploadedFile) {
            imageUrls.add(uploadedFile.url);
            completedUploads++;
          },
        );

        if (hasError) break;
      }
      if (hasError) return;

      // --------------------- 3. VIDEO UPLOAD ---------------------
      final List<String> videoUrls = [];
      // for (final video in videos) {
      //   while (UploadNotificationService.isPaused) {
      //     await Future.delayed(const Duration(milliseconds: 200));
      //   }
      //   if (UploadNotificationService.isCancelled) {
      //     UploadNotificationService.dismiss();
      //     return;
      //   }
      //   // if (UploadNotificationService.isCancelled) return;
      //
      //   final Either<Failure, UploadedFile> uploadResult =
      //   await uploadFileUseCase(video.path, onProgress: (p) => updateProgress(p));
      //
      //   uploadResult.fold(
      //         (failure) {
      //       final message =
      //           failure.message ?? 'Failed to upload video. Please try again.';
      //       AppSnackbar.showError(message);
      //       hasError = true;
      //     },
      //         (uploadedFile) {
      //       videoUrls.add(uploadedFile.url);
      //       completedUploads++;
      //     },
      //   );
      //   if (hasError) break;
      // }
      for (final video in videosForUpload) {
        while (UploadNotificationService.isPaused) {
          await Future.delayed(const Duration(milliseconds: 200));
        }

        if (UploadNotificationService.isCancelled) {
          UploadNotificationService.dismiss();
          throw Exception("Upload Cancelled");
        }

        if (video.path.startsWith('http')) {
          videoUrls.add(video.path);
          completedUploads++;
          continue;
        }

        final result = await uploadFileUseCase(
          video.path,
          onProgress: (p) {
            final overall = ((completedUploads + p / 100) / totalUploads * 100)
                .round()
                .clamp(0, 99);

            UploadNotificationService.updateProgress(overall);
          },
        );

        result.fold(
          (f) {
            AppSnackbar.showError(f.message ?? 'Video upload failed');
            hasError = true;
          },
          (u) {
            videoUrls.add(u.url);
            completedUploads++;
          },
        );

        if (hasError) break;
      }
      if (hasError) return;

      // --------------------- 3A. VIDEO COVER IMAGE UPLOAD ---------------------
      String? videoCoverImageUrl;
      if (videosForUpload.isNotEmpty) {
        final coverUploadResult =
            await CreatePostService._uploadVideoCoverImage(
              videosForUpload.first.path,
              uploadFileUseCase,
              onProgress: (p) => updateProgress(p),
            );
        coverUploadResult.fold(
          (failure) {
            AppSnackbar.showError(
              failure.message ?? 'Failed to upload the video cover image.',
            );
            hasError = true;
          },
          (url) {
            videoCoverImageUrl = url;
            completedUploads++;
          },
        );
      }
      if (hasError) return;

      // --------------------- 4. EFFECT IMAGE UPLOAD ---------------------
      String? effectImageUrl = effectImage;
      if (effectImage != null && effectImage.isNotEmpty) {
        if (!effectImage.startsWith('http')) {
          while (UploadNotificationService.isPaused) {
            await Future.delayed(const Duration(milliseconds: 200));
          }
          // if (UploadNotificationService.isCancelled) return;

          if (UploadNotificationService.isCancelled) {
            UploadNotificationService.dismiss();
            return;
          }
          Either<Failure, String> uploadResult;
          if (effectImage.startsWith('assets/')) {
            uploadResult = await _uploadAssetImage(
              effectImage,
              uploadFileUseCase,
              onProgress: (p) => updateProgress(p),
            );
          } else {
            final result = await uploadFileUseCase(
              effectImage,
              onProgress: (p) => updateProgress(p),
            );
            uploadResult = result.fold((f) => Left(f), (u) => Right(u.url));
          }

          uploadResult.fold(
            (failure) {
              final message =
                  failure.message ?? 'Failed to upload effect image.';
              AppSnackbar.showError(message);
              hasError = true;
            },
            (url) {
              effectImageUrl = url;
              completedUploads++;
            },
          );
          if (hasError) return;
        }
      }

      // --------------------- 5. FINALIZE POST ---------------------
      final String coverImage =
          videoCoverImageUrl ??
          (imageUrls.isNotEmpty
              ? imageUrls.first
              : (videoUrls.isNotEmpty ? videoUrls.first : ''));
      // final bool isEffectApplied = effectImageUrl != null && effectImageUrl.isNotEmpty;
      // Determine if effect is applied
      final bool isEffectApplied =
          effectImageUrl != null && effectImageUrl!.isNotEmpty;

      final createReelUseCase = sl<CreateReel>();
      final String? safeEmotionTag = emotionTag;
      final bool hasEmotionTag =
          contentType == ContentType.emotions &&
          safeEmotionTag != null &&
          safeEmotionTag.isNotEmpty;
      final String emojiForPost = hasEmotionTag
          ? (emotionTagToEmoji[safeEmotionTag] ?? '😊')
          : '😊';

      final postTitle = CreateReelTextHelper.resolveApiTitle(
        explicitTitle: trimmedTitle,
        emotionTag: emotionTag,
        textPostContent: textPostContent,
        contentType: contentType,
      );

      final songsParam = audioUrl ?? selectedMusic;
      final audioBgHex = isAudioPost ? _songImageForAudioPost(audioBg) : null;
      final songImageParam = isAudioPost ? audioBgHex : (audioBg ?? songImage);

      final params = CreateReelParams(
        title: postTitle,
        description: description,
        image: imageUrls,
        emoji: emojiForPost,
        videoUrl: videoUrls,
        coverImage: coverImage,
        status: true,
        reelType: 'Post',
        postType: _postTypeForReel(
          isAudioPost: isAudioPost,
          videoUrls: videoUrls,
          imageUrls: imageUrls,
        ),
        songs: songsParam,
        trackId: trackId,
        songImage: songImageParam,
        caption: trimmedCaption.isNotEmpty ? trimmedCaption : null,
        hashtag: hashtags.isNotEmpty ? hashtags : null,
        shareTo: shareTo,
        tiktokOptions: _tiktokOptionsForShareTo(shareTo),
        tagged: taggedUserIds,
        businessTag: businessTags,
        effectImage: effectImageUrl,
        effectName: effectName,
        isEffectApplied: isEffectApplied,
        voteEnabled: voteEnabled,
        voteOptions: voteOptions,
        voteExpiry: voteExpiry,
        contentType: contentType,
        challengeEffectName: challengeEffectName,
        emotionTag: emotionTag,
        moodBackground: audioBgHex ?? moodBackground,
        location: await _buildLocationGeoJson(
          location,
          locationLat,
          locationLng,
        ),
        link: link ?? '',
        isVisibility: isVisibility,
        textPostContent: textPostContent,
        policies: policies,
        allowComments: allowComments,
        allowReuseOfContent: allowReuseOfContent,
        contentDisclosureAds: contentDisclosureAds,
        alternativeText: alternativeText,
        aiGeneratedContent: aiGeneratedContent,
        identifySimilarProducts: identifySimilarProducts,
        allowVisualSearch: allowVisualSearch,
        saveToDevice: saveToDevice,
        saveWithWatermark: saveWithWatermark,
        audienceControl: audienceControl,
      );

      final Either<Failure, Unit> createResult = await createReelUseCase(
        params,
      );

      createResult.fold(
        (failure) {
          String message;
          if (failure is ValidationFailure) {
            message = CreateReelTextHelper.messageForValidationFailure(failure);
          } else {
            message =
                failure.message ?? 'Failed to create post. Please try again.';
          }
          AppSnackbar.showError(message);
        },
        (_) {
          UploadNotificationService.updateProgress(100);
          if (context.mounted) {
            UploadNotificationService.dismiss();
          }
          if (context.mounted) {
            // final timestamp = DateTime.now().millisecondsSinceEpoch;
            // context.go('${AppRoutes.socialNavigation}?refresh=true&t=$timestamp');
          }
        },
      );
    }
    // finally {
    //   if (context.mounted) {
    //     UploadNotificationService.dismiss();
    //   }
    // }
    finally {
      if (UploadNotificationService.isCancelled) {
        UploadNotificationService.dismiss();
      }
    }
  }

  /// Submits a story with the provided media and content
  static Future<void> submitStory({
    required BuildContext context,
    required List<SelectedImage> images,
    List<SelectedVideo> videos = const [],
    required String caption,
    required String hashtags,
    String? selectedMusic,
    String? trackId,
    String? songImage,
    String? effectImage,
    String? effectName,
    List<String>? taggedUserIds,
    required ValueNotifier<bool> isPostingNotifier,
    bool? voteEnabled,
    List<String>? voteOptions,
    String? voteExpiry,
    ContentType? contentType,
    String? title,
    String? challengeEffectName,
    String? emotionTag,
    String? moodBackground,
    String? audioPath,
    String? audioBg,
    String? location,
    double? locationLat,
    double? locationLng,
    String? link,
    bool isVisibility = true,
    bool allowDownload = false,
  }) async {
    // if (isPostingNotifier.value) return;

    final isEmotionStory = contentType == ContentType.emotions;
    final isAudioStory = audioPath != null && audioPath.isNotEmpty;

    // Frontend validation: require media unless emotion-only or audio-only story
    if (images.isEmpty && videos.isEmpty && !isEmotionStory && !isAudioStory) {
      AppSnackbar.showError('Please select at least one image or a video.');
      return;
    }

    final trimmedCaption = caption.trim();
    isPostingNotifier.value = true;

    if (context.mounted) {
      UploadNotificationService.show(message: 'Uploading story...');
    }

    try {
      // Combine caption and hashtags into description
      final description = [
        trimmedCaption,
        hashtags,
      ].where((element) => element.isNotEmpty).join('\n');

      // Use original images (no overlay processing). Audio stories skip FFmpeg preview video.
      final List<SelectedImage> processedImages = List.from(images);
      final List<SelectedVideo> videosForUpload = isAudioStory
          ? <SelectedVideo>[]
          : List<SelectedVideo>.from(videos);

      // For emotion-only stories with no media, use a placeholder mood card image
      if (isEmotionStory && processedImages.isEmpty && videos.isEmpty) {
        final placeholderPath = await _createEmotionPlaceholderImage(
          emotionTag,
        );
        if (placeholderPath != null) {
          processedImages.add(
            SelectedImage(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              path: placeholderPath,
            ),
          );
        } else {
          isPostingNotifier.value = false;
          AppSnackbar.showError(
            'Could not create mood card. Please try again.',
          );
          return;
        }
      }

      // Use upload API to get media URLs
      final uploadFileUseCase = sl<UploadFile>();
      bool hasError = false;

      // 1. Upload audio file for audio stories (to get audioUrl)
      String? audioUrl;
      if (audioPath != null && audioPath.isNotEmpty) {
        final audioFile = File(audioPath);
        if (await audioFile.exists()) {
          final Either<Failure, UploadedFile> audioUploadResult =
              await uploadFileUseCase(audioPath);
          audioUploadResult.fold(
            (failure) {
              AppSnackbar.showError(
                failure.message ?? 'Failed to upload audio. Please try again.',
              );
              hasError = true;
            },
            (uploadedFile) {
              audioUrl = uploadedFile.url;
            },
          );
          if (hasError) return;
        }
      }

      // 2. Upload images (audio stories: optional single text-overlay only — no video thumbs)
      final List<String> imageUrls = [];
      if (isAudioStory) {
        processedImages.removeWhere(
          (img) =>
              img.path.contains('audio_video_') ||
              img.path.contains('audio_thumb_'),
        );
        if (processedImages.length > 1) {
          processedImages.removeRange(1, processedImages.length);
        }
      }

      for (final image in processedImages) {
        if (image.path.startsWith('http')) {
          imageUrls.add(image.path);
          continue;
        }

        final Either<Failure, UploadedFile> uploadResult =
            await uploadFileUseCase(image.path);

        uploadResult.fold(
          (failure) {
            final message =
                failure.message ?? 'Failed to upload image. Please try again.';
            AppSnackbar.showError(message);
            hasError = true;
          },
          (uploadedFile) {
            imageUrls.add(uploadedFile.url);
          },
        );

        if (hasError) break;
      }

      if (hasError) return;

      // 3. Upload all videos (skipped for audio-only stories)
      final List<String> videoUrls = [];

      if (videosForUpload.isNotEmpty) {
        for (final video in videosForUpload) {
          if (video.path.startsWith('http')) {
            videoUrls.add(video.path);
            continue;
          }

          final Either<Failure, UploadedFile> uploadResult =
              await uploadFileUseCase(video.path);

          uploadResult.fold(
            (failure) {
              final message =
                  failure.message ??
                  'Failed to upload video. Please try again.';
              AppSnackbar.showError(message);
              hasError = true;
            },
            (uploadedFile) {
              videoUrls.add(uploadedFile.url);
            },
          );

          if (hasError) break;
        }
      }

      if (hasError) return;

      // 4. Upload effect image if provided
      String? effectImageUrl = effectImage;
      if (effectImage != null && effectImage.isNotEmpty) {
        if (effectImage.startsWith('http')) {
          // Already a URL, use as-is
          effectImageUrl = effectImage;
        } else if (effectImage.startsWith('assets/')) {
          // Asset path - load from bundle and upload
          final uploadResult = await _uploadAssetImage(
            effectImage,
            uploadFileUseCase,
          );

          uploadResult.fold(
            (failure) {
              final message =
                  failure.message ??
                  'Failed to upload effect image. Please try again.';
              AppSnackbar.showError(message);
              hasError = true;
            },
            (url) {
              effectImageUrl = url;
            },
          );

          if (hasError) return;
        } else {
          // Local file path, need to upload
          final Either<Failure, UploadedFile> uploadResult =
              await uploadFileUseCase(effectImage);

          uploadResult.fold(
            (failure) {
              final message =
                  failure.message ??
                  'Failed to upload effect image. Please try again.';
              AppSnackbar.showError(message);
              hasError = true;
            },
            (uploadedFile) {
              effectImageUrl = uploadedFile.url;
            },
          );

          if (hasError) return;
        }
      }

      // Determine cover image (Prioritize Image > First Video > Empty)
      final String coverImage = imageUrls.isNotEmpty
          ? imageUrls.first
          : (videoUrls.isNotEmpty ? videoUrls.first : '');

      // Determine post type based on media combinations
      final String postType = isAudioStory
          ? 'Audio'
          : videoUrls.isNotEmpty
          ? (imageUrls.isNotEmpty ? 'Mixed' : 'Video')
          : 'Image';

      final createStoryUseCase = sl<CreateStory>();

      // Use emotion emoji when posting an emotion story
      final String? safeEmotionTagStory = emotionTag;
      final bool hasEmotionTagStory =
          contentType == ContentType.emotions &&
          safeEmotionTagStory != null &&
          safeEmotionTagStory.isNotEmpty;
      final String emojiForStory = hasEmotionTagStory
          ? (emotionTagToEmoji[safeEmotionTagStory] ?? '☀️✨')
          : '☀️✨';

      final String storyTitle =
          title ??
          (trimmedCaption.isNotEmpty
              ? trimmedCaption
              : (hasEmotionTagStory
                    ? 'Feeling ${safeEmotionTagStory[0].toUpperCase()}${safeEmotionTagStory.substring(1)}'
                    : ''));

      // For audio posts: use Songs=audioUrl, SongImage=bgColorHex
      final storySongsParam = audioUrl ?? selectedMusic;
      final storyAudioBgHex = isAudioStory
          ? _songImageForAudioPost(audioBg)
          : null;
      final storySongImageParam = isAudioStory
          ? storyAudioBgHex
          : (audioBg ?? songImage);

      final params = CreateStoryParams(
        title: storyTitle,
        description: description.isNotEmpty ? description : '',
        image: imageUrls,
        emoji: emojiForStory,
        videoUrl: videoUrls, // Pass the full list of video URLs
        coverImage: coverImage,
        status: true,
        postType: postType,
        songs: storySongsParam,
        trackId: trackId,
        songImage: storySongImageParam,
        caption: trimmedCaption.isNotEmpty ? trimmedCaption : null,
        hashtag: hashtags.isNotEmpty ? hashtags : null,
        tagged: taggedUserIds,
        effectImage: effectImageUrl,
        effectName: effectName,
        voteEnabled: voteEnabled,
        voteOptions: voteOptions,
        voteExpiry: voteExpiry,
        contentType: contentType,
        challengeEffectName: challengeEffectName,
        emotionTag: emotionTag,
        moodBackground: storyAudioBgHex ?? moodBackground,
        location: await _buildLocationGeoJson(
          location,
          locationLat,
          locationLng,
        ),
        link: link ?? '',
        isVisibility: isVisibility,
        allowDownload: allowDownload,
      );
      UploadNotificationService.updateProgress(100);

      final Either<Failure, Unit> createResult = await createStoryUseCase(
        params,
      );

      createResult.fold((failure) {
        if (context.mounted) UploadNotificationService.dismiss();
        String message;
        if (failure is ValidationFailure) {
          // Handle validation errors with user-friendly messages
          final validationFailure = failure;
          if (validationFailure.hasFieldError('title')) {
            message = 'Please add a title to your story';
          } else if (validationFailure.hasFieldError('description')) {
            message = 'Please add a description to your story';
          } else {
            // Use the first validation error message or fallback
            message = validationFailure.getAllMessages();
            if (message.isEmpty || message == 'Validation error occurred') {
              message = 'Please check your story details and try again';
            }
          }
        } else {
          message =
              failure.message ?? 'Failed to create story. Please try again.';
        }
        // AppSnackbar.showError(message);
      }, (_) {});
    } finally {
      // if (context.mounted) {
      //   UploadNotificationService.dismiss();
      //   isPostingNotifier.value = false;
      // }
      if (UploadNotificationService.isCancelled) {
        isPostingNotifier.value = false;
        UploadNotificationService.dismiss();
      }
    }
  }

  /// Saves a draft with the provided media and content
  static Future<void> saveDraft({
    required BuildContext context,
    required List<SelectedImage> images,
    List<SelectedVideo> videos = const [],
    String title = '',
    required String caption,
    required String hashtags,
    String? selectedMusic,
    String? trackId,
    String? effectImage,
    String? effectName,
    List<String>? taggedUserIds,
    required ValueNotifier<bool> isSavingNotifier,
  }) async {
    if (isSavingNotifier.value) return;

    // Frontend validation: Check if both lists are empty
    if (images.isEmpty && videos.isEmpty) {
      AppSnackbar.showError('Please select at least one image or a video.');
      return;
    }

    isSavingNotifier.value = true;

    try {
      // Combine caption and hashtags into description
      final description = [
        caption,
        hashtags,
      ].where((element) => element.isNotEmpty).join('\n');

      // Use upload API to get media URLs
      final uploadFileUseCase = sl<UploadFile>();

      // 1. Upload all images
      final List<String> imageUrls = [];
      bool hasError = false;

      for (final image in images) {
        final Either<Failure, UploadedFile> uploadResult =
            await uploadFileUseCase(image.path);

        uploadResult.fold(
          (failure) {
            final message =
                failure.message ?? 'Failed to upload image. Please try again.';
            AppSnackbar.showError(message);
            hasError = true;
          },
          (uploadedFile) {
            imageUrls.add(uploadedFile.url);
          },
        );

        if (hasError) break;
      }

      if (hasError) return;

      // 2. Upload all videos
      final List<String> videoUrls = [];

      if (videos.isNotEmpty) {
        for (final video in videos) {
          final Either<Failure, UploadedFile> uploadResult =
              await uploadFileUseCase(video.path);

          uploadResult.fold(
            (failure) {
              final message =
                  failure.message ??
                  'Failed to upload video. Please try again.';
              AppSnackbar.showError(message);
              hasError = true;
            },
            (uploadedFile) {
              videoUrls.add(uploadedFile.url);
            },
          );

          if (hasError) break;
        }
      }

      if (hasError) return;

      // 3. Upload effect image if provided
      String? effectImageUrl = effectImage;
      if (effectImage != null && effectImage.isNotEmpty) {
        if (effectImage.startsWith('http')) {
          // Already a URL, use as-is
          effectImageUrl = effectImage;
        } else if (effectImage.startsWith('assets/')) {
          // Asset path - load from bundle and upload
          final uploadResult = await _uploadAssetImage(
            effectImage,
            uploadFileUseCase,
          );

          uploadResult.fold(
            (failure) {
              final message =
                  failure.message ??
                  'Failed to upload effect image. Please try again.';
              AppSnackbar.showError(message);
              hasError = true;
            },
            (url) {
              effectImageUrl = url;
            },
          );

          if (hasError) return;
        } else {
          // Local file path, need to upload
          final Either<Failure, UploadedFile> uploadResult =
              await uploadFileUseCase(effectImage);

          uploadResult.fold(
            (failure) {
              final message =
                  failure.message ??
                  'Failed to upload effect image. Please try again.';
              AppSnackbar.showError(message);
              hasError = true;
            },
            (uploadedFile) {
              effectImageUrl = uploadedFile.url;
            },
          );

          if (hasError) return;
        }
      }

      // Determine cover image (Prioritize Image > First Video > Empty)
      final String coverImage = imageUrls.isNotEmpty
          ? imageUrls.first
          : (videoUrls.isNotEmpty ? videoUrls.first : '');

      // Determine if effect is applied
      final bool isEffectApplied =
          effectImageUrl != null && effectImageUrl!.isNotEmpty;

      final createReelDraftUseCase = sl<CreateReelDraft>();

      final draftTitle = title.isNotEmpty
          ? title
          : (caption.isNotEmpty ? caption : '');
      final params = CreateReelDraftParams(
        title: draftTitle,
        description: description.isNotEmpty ? description : '',
        image: imageUrls,
        emoji: '',
        videoUrl: videoUrls,
        coverImage: coverImage,
        status: true,
        reelType: 'Post',
        songs: selectedMusic,
        trackId: trackId,
        caption: caption.isNotEmpty ? caption : null,
        hashtag: hashtags.isNotEmpty ? hashtags : null,
        tagged: taggedUserIds,
        effectImage: effectImageUrl,
        effectName: effectName,
        isEffectApplied: isEffectApplied,
      );
      UploadNotificationService.updateProgress(100);

      final Either<Failure, Unit> createResult = await createReelDraftUseCase(
        params,
      );

      createResult.fold(
        (failure) {
          String message;
          if (failure is ValidationFailure) {
            // Handle validation errors with user-friendly messages
            final validationFailure = failure;
            if (validationFailure.hasFieldError('description')) {
              message = 'Please add a description to your draft';
            } else {
              // Use the first validation error message or fallback
              message = validationFailure.getAllMessages();
              if (message.isEmpty || message == 'Validation error occurred') {
                message = 'Please check your draft details and try again';
              }
            }
          } else {
            message =
                failure.message ?? 'Failed to save draft. Please try again.';
          }
          AppSnackbar.showError(message);
        },
        (_) {
          AppSnackbar.showSuccess(ToastMessages.draftSaved);
          if (context.mounted) {
            context.pop();
          }
        },
      );
    } finally {
      if (context.mounted) {
        isSavingNotifier.value = false;
      }
    }
  }

  /// Updates an existing draft with the provided media and content
  static Future<void> updateDraft({
    required BuildContext context,
    required int reelDraftPostId,
    required List<SelectedImage> images,
    List<SelectedVideo> videos = const [],
    String title = '',
    required String caption,
    required String hashtags,
    String? selectedMusic,
    String? trackId,
    String? effectImage,
    String? effectName,
    List<String>? taggedUserIds,
    required ValueNotifier<bool> isSavingNotifier,
  }) async {
    if (isSavingNotifier.value) return;

    // Frontend validation: Check if both lists are empty
    if (images.isEmpty && videos.isEmpty) {
      AppSnackbar.showError('Please select at least one image or a video.');
      return;
    }

    isSavingNotifier.value = true;

    try {
      // Combine caption and hashtags into description
      final description = [
        caption,
        hashtags,
      ].where((element) => element.isNotEmpty).join('\n');

      // Use upload API to get media URLs (reuse existing or upload new files)
      final uploadFileUseCase = sl<UploadFile>();

      // 1. Resolve image URLs (keep http URLs, upload local files)
      final List<String> imageUrls = [];
      bool hasError = false;

      for (final image in images) {
        if (image.path.startsWith('http')) {
          imageUrls.add(image.path);
        } else {
          final Either<Failure, UploadedFile> uploadResult =
              await uploadFileUseCase(image.path);

          uploadResult.fold(
            (failure) {
              final message =
                  failure.message ??
                  'Failed to upload image. Please try again.';
              AppSnackbar.showError(message);
              hasError = true;
            },
            (uploadedFile) {
              imageUrls.add(uploadedFile.url);
            },
          );

          if (hasError) break;
        }
      }

      if (hasError) return;

      // 2. Resolve video URLs (keep http URLs, upload local files)
      final List<String> videoUrls = [];

      if (videos.isNotEmpty) {
        for (final video in videos) {
          if (video.path.startsWith('http')) {
            videoUrls.add(video.path);
          } else {
            final Either<Failure, UploadedFile> uploadResult =
                await uploadFileUseCase(video.path);

            uploadResult.fold(
              (failure) {
                final message =
                    failure.message ??
                    'Failed to upload video. Please try again.';
                AppSnackbar.showError(message);
                hasError = true;
              },
              (uploadedFile) {
                videoUrls.add(uploadedFile.url);
              },
            );

            if (hasError) break;
          }
        }
      }

      if (hasError) return;

      // 3. Resolve effect image URL (keep http URLs, upload local files)
      String? effectImageUrl = effectImage;
      if (effectImage != null && effectImage.isNotEmpty) {
        if (!effectImage.startsWith('http')) {
          // Local file path, need to upload
          final Either<Failure, UploadedFile> uploadResult =
              await uploadFileUseCase(effectImage);

          uploadResult.fold(
            (failure) {
              final message =
                  failure.message ??
                  'Failed to upload effect image. Please try again.';
              AppSnackbar.showError(message);
              hasError = true;
            },
            (uploadedFile) {
              effectImageUrl = uploadedFile.url;
            },
          );

          if (hasError) return;
        }
        // If it already starts with 'http', it's already a URL, use as-is
      }

      // Determine cover image (Prioritize Image > First Video > Empty)
      final String coverImage = imageUrls.isNotEmpty
          ? imageUrls.first
          : (videoUrls.isNotEmpty ? videoUrls.first : '');

      // Determine if effect is applied
      final bool isEffectApplied =
          effectImageUrl != null && effectImageUrl!.isNotEmpty;

      final updateReelDraftUseCase = sl<UpdateReelDraft>();

      final draftTitleUpdate = title.isNotEmpty
          ? title
          : (caption.isNotEmpty ? caption : '');
      final params = CreateReelDraftParams(
        title: draftTitleUpdate,
        description: description.isNotEmpty ? description : '',
        image: imageUrls,
        emoji: '',
        videoUrl: videoUrls,
        coverImage: coverImage,
        status: true,
        reelType: 'Post',
        songs: selectedMusic,
        trackId: trackId,
        caption: caption.isNotEmpty ? caption : null,
        hashtag: hashtags.isNotEmpty ? hashtags : null,
        tagged: taggedUserIds,
        effectImage: effectImageUrl,
        effectName: effectName,
        isEffectApplied: isEffectApplied,
      );

      final Either<Failure, Unit> updateResult = await updateReelDraftUseCase(
        reelDraftPostId,
        params,
      );

      updateResult.fold(
        (failure) {
          String message;
          if (failure is ValidationFailure) {
            // Handle validation errors with user-friendly messages
            final validationFailure = failure;
            if (validationFailure.hasFieldError('description')) {
              message = 'Please add a description to your draft';
            } else {
              message = validationFailure.getAllMessages();
              if (message.isEmpty || message == 'Validation error occurred') {
                message = 'Please check your draft details and try again';
              }
            }
          } else {
            message =
                failure.message ?? 'Failed to update draft. Please try again.';
          }
          AppSnackbar.showError(message);
        },
        (_) {
          AppSnackbar.showSuccess(ToastMessages.draftUpdated);
          if (context.mounted) {
            context.pop();
          }
        },
      );
    } finally {
      if (context.mounted) {
        isSavingNotifier.value = false;
      }
    }
  }

  /// Updates a post with the provided media and content
  static Future<void> updatePost({
    required BuildContext context,
    required String postId,
    required List<SelectedImage> images,
    List<SelectedVideo> videos = const [],
    required String caption,
    required String hashtags,
    String? selectedMusic,
    String? trackId,
    String? songImage,
    String? effectImage,
    String? effectName,
    List<String>? taggedUserIds,
    required ValueNotifier<bool> isPostingNotifier,
  }) async {
    if (isPostingNotifier.value) return;

    final trimmedCaption = caption.trim();
    isPostingNotifier.value = true;

    try {
      // Combine caption and hashtags into description
      final description = [
        trimmedCaption,
        hashtags,
      ].where((element) => element.isNotEmpty).join('\n');

      // Use upload API to get media URLs for new files
      final uploadFileUseCase = sl<UploadFile>();

      // 1. Upload new images (only if they're local files, not network URLs)
      final List<String> imageUrls = [];
      bool hasError = false;

      for (final image in images) {
        // Check if it's a network URL (starts with http) or local file
        if (image.path.startsWith('http')) {
          // Already a network URL, use as-is
          imageUrls.add(image.path);
        } else {
          // Local file, upload it
          final Either<Failure, UploadedFile> uploadResult =
              await uploadFileUseCase(image.path);

          uploadResult.fold(
            (failure) {
              final message =
                  failure.message ??
                  'Failed to upload image. Please try again.';
              AppSnackbar.showError(message);
              hasError = true;
            },
            (uploadedFile) {
              imageUrls.add(uploadedFile.url);
            },
          );

          if (hasError) break;
        }
      }

      if (hasError) return;

      // 2. Upload new videos (only if they're local files, not network URLs)
      final List<String> videoUrls = [];

      if (videos.isNotEmpty) {
        for (final video in videos) {
          // Check if it's a network URL (starts with http) or local file
          if (video.path.startsWith('http')) {
            // Already a network URL, use as-is
            videoUrls.add(video.path);
          } else {
            // Local file, upload it
            final Either<Failure, UploadedFile> uploadResult =
                await uploadFileUseCase(video.path);

            uploadResult.fold(
              (failure) {
                final message =
                    failure.message ??
                    'Failed to upload video. Please try again.';
                AppSnackbar.showError(message);
                hasError = true;
              },
              (uploadedFile) {
                videoUrls.add(uploadedFile.url);
              },
            );

            if (hasError) break;
          }
        }
      }

      if (hasError) return;

      // Note: UpdateReelParams doesn't support effectImage/effectName,
      // so effect images are not handled in updatePost

      // Determine cover image (Prioritize Image > First Video > Empty)
      final String coverImage = imageUrls.isNotEmpty
          ? imageUrls.first
          : (videoUrls.isNotEmpty ? videoUrls.first : '');

      final updateReelUseCase = sl<UpdateReel>();

      final params = UpdateReelParams(
        id: postId,
        title: trimmedCaption.isNotEmpty ? trimmedCaption : '',
        description: description.isNotEmpty ? description : '',
        image: imageUrls,
        emozi: '😊',
        videoUrl: videoUrls,
        coverImage: coverImage,
        status: true,
        reelType: 'Post',
        songs: selectedMusic,
        hashtag: hashtags.isNotEmpty ? hashtags : null,
        caption: trimmedCaption.isNotEmpty ? trimmedCaption : null,
        tagged: taggedUserIds,
      );

      final Either<Failure, Unit> updateResult = await updateReelUseCase(
        params,
      );

      updateResult.fold(
        (failure) {
          String message;
          if (failure is ValidationFailure) {
            message = failure.getAllMessages();
            if (message.isEmpty || message == 'Validation error occurred') {
              message = 'Please check your post details and try again';
            }
          } else {
            message =
                failure.message ?? 'Failed to update post. Please try again.';
          }
          AppSnackbar.showError(message);
        },
        (_) {
          AppSnackbar.showSuccess(ToastMessages.postUpdated);
          if (context.mounted) {
            // Navigate back to profile page
            context.pop();
          }
        },
      );
    } finally {
      if (context.mounted) {
        isPostingNotifier.value = false;
      }
    }
  }
}

class SubmitHelper {
  /// Create a placeholder mood card image for emotion-only posts
  static Future<String?> _createEmotionPlaceholderImage(
    String? emotionTag,
  ) async {
    try {
      const int width = 1080;
      const int height = 1080;
      final img.Image baseImage = img.Image(width: width, height: height);
      // Mood-based solid color (warm for happy, muted for sad, etc.)
      final isHappy = emotionTag == 'happy';
      final isSad = emotionTag == 'sad';
      final isCalm = emotionTag == 'neutral';
      int r = 17, g = 17, b = 17;
      if (isHappy) {
        r = 255;
        g = 100;
        b = 130;
      } else if (isSad) {
        r = 50;
        g = 50;
        b = 70;
      } else if (isCalm) {
        r = 80;
        g = 120;
        b = 140;
      } else {
        r = 60;
        g = 60;
        b = 80; // mixed - muted
      }
      img.fill(baseImage, color: img.ColorRgba8(r, g, b, 255));
      final bytes = img.encodePng(baseImage);
      final path =
          '${Directory.systemTemp.path}/emotion_placeholder_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(path);
      await file.writeAsBytes(bytes);
      return path;
    } catch (e) {
      print('Error creating emotion placeholder: $e');
      return null;
    }
  }

  /// Helper method to upload an asset image by loading it as bytes and writing to temp file
  static Future<Either<Failure, String>> _uploadAssetImage(
    String assetPath,
    UploadFile uploadFileUseCase, {
    void Function(int percent)? onProgress,
  }) async {
    try {
      // Load asset bytes
      final ByteData assetData = await rootBundle.load(assetPath);
      final Uint8List bytes = assetData.buffer.asUint8List();

      // Create temporary file
      final tempDir = Directory.systemTemp;
      final tempFile = File(
        '${tempDir.path}/effect_${DateTime.now().millisecondsSinceEpoch}_${assetPath.split('/').last}',
      );
      await tempFile.writeAsBytes(bytes);

      // Upload the temp file
      final uploadResult = await uploadFileUseCase(
        tempFile.path,
        onProgress: onProgress,
      );

      // Delete temp file after upload
      try {
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      } catch (_) {
        // Ignore cleanup errors
      }

      return uploadResult.fold(
        (failure) => Left(failure),
        (uploadedFile) => Right(uploadedFile.url),
      );
    } catch (e) {
      return Left(
        ServerFailure(message: 'Failed to load asset image: ${e.toString()}'),
      );
    }
  }

  static Future<Map<String, dynamic>?> _buildLocationGeoJson(
    String? location,
    double? locationLat,
    double? locationLng,
  ) async {
    if (location == null || location.isEmpty) return null;
    if (locationLat == null || locationLng == null) return null;
    if (!await PermissionHelper.instance.isLocationPermissionAllowed()) {
      return null;
    }
    final lng = locationLng;
    final lat = locationLat;
    return {
      'type': 'Point',
      'coordinates': [lng, lat],
      if (location.trim().isNotEmpty) 'address': location.trim(),
    };
  }

  /// Upload post in background (progress notification independent of page)
  /// 15 April comment
  // static Future<void> submitPostInBackground({
  //   required BuildContext context,
  //   required List<SelectedImage> images,
  //   List<SelectedVideo> videos = const [],
  //   required String caption,
  //   required String hashtags,
  //   List<String>? shareTo,
  //
  //   String? selectedMusic,
  //   String? trackId,
  //   String? songImage,
  //   String? effectImage,
  //   String? effectName,
  //   List<String>? taggedUserIds,
  //   // required ValueNotifier<bool> isPostingNotifier,
  //   bool? voteEnabled,
  //   List<String>? voteOptions,
  //   String? voteExpiry,
  //   ContentType? contentType,
  //   String? title,
  //   String? challengeEffectName,
  //   String? emotionTag,
  //   String? moodBackground,
  //   String? emotionVisibility,
  //   String? audioPath,
  //   String? audioBg,
  //   String? location,
  //   double? locationLat,
  //   double? locationLng,
  //   String? link,
  //   bool isVisibility = true,
  //   String? textPostContent,
  //   String? policies,
  //   bool allowComments = true,
  //   bool allowReuseOfContent = true,
  //   bool contentDisclosureAds = false,
  //   String? alternativeText,
  //   bool aiGeneratedContent = false,
  //   bool identifySimilarProducts = false,
  //   bool allowVisualSearch = true,
  //   bool saveToDevice = false,
  //   bool saveWithWatermark = false,
  //   String audienceControl = 'public',
  // }) async {
  //   final isEmotionPost = contentType == ContentType.emotions;
  //   final isTextPost = contentType == ContentType.text;
  //
  //   // Frontend validation: require at least one image or video (except emotion-only or text-only posts)
  //   if (images.isEmpty && videos.isEmpty && !isEmotionPost && !isTextPost) {
  //     AppSnackbar.showError('Please select at least one image or a video.');
  //     return;
  //   }
  //
  //   final trimmedCaption = caption.trim();
  //
  //   if (context.mounted) {
  //     // UploadNotificationService.show(message: 'Uploading post...');
  //     UploadNotificationService.show(
  //       message: 'Uploading post...',
  //       onCancel: () {
  //         UploadNotificationService.cancel();
  //       },
  //     );
  //   }
  //
  //   try {
  //     // Combine caption and hashtags into description
  //     final description = [
  //       trimmedCaption,
  //       hashtags,
  //     ].where((element) => element.isNotEmpty).join('\n');
  //
  //     // Copy original images
  //     final List<SelectedImage> processedImages = List.from(images);
  //
  //     // For emotion-only posts with no media, use placeholder
  //     if (isEmotionPost && processedImages.isEmpty && videos.isEmpty) {
  //       final placeholderPath = await _createEmotionPlaceholderImage(emotionTag);
  //       if (placeholderPath != null) {
  //         processedImages.add(
  //           SelectedImage(
  //             id: DateTime.now().millisecondsSinceEpoch.toString(),
  //             path: placeholderPath,
  //           ),
  //         );
  //       } else {
  //         AppSnackbar.showError('Could not create mood card. Please try again.');
  //         return;
  //       }
  //     }
  //
  //     print('Processed images count: ${processedImages.length}');
  //     print('=== IMAGE PROCESSING COMPLETE ===');
  //
  //     final uploadFileUseCase = sl<UploadFile>();
  //     bool hasError = false;
  //
  //     // Count total uploads for progress
  //     int totalUploads = processedImages.length + videos.length;
  //     if (audioPath != null && audioPath.isNotEmpty) totalUploads++;
  //     if (effectImage != null &&
  //         effectImage.isNotEmpty &&
  //         !effectImage.startsWith('http')) totalUploads++;
  //     totalUploads = totalUploads > 0 ? totalUploads : 1;
  //
  //     int completedUploads = 0;
  //     void updateProgress(int filePercent) {
  //       final overall =
  //       ((completedUploads + filePercent / 100) / totalUploads * 100)
  //           .round()
  //           .clamp(0, 99);
  //       UploadNotificationService.updateProgress(overall);
  //     }
  //
  //     // --------------------- 1. AUDIO UPLOAD ---------------------
  //     String? audioUrl;
  //     if (audioPath != null && audioPath.isNotEmpty) {
  //       if (UploadNotificationService.isCancelled) {
  //         // hasError = true;
  //         UploadNotificationService.dismiss();
  //         return;
  //       } else {
  //         final audioFile = File(audioPath);
  //         if (await audioFile.exists()) {
  //           final Either<Failure, UploadedFile> audioUploadResult =
  //           await uploadFileUseCase(audioPath, onProgress: (p) => updateProgress(p));
  //
  //           audioUploadResult.fold(
  //                 (failure) {
  //               AppSnackbar.showError(failure.message ??
  //                   'Failed to upload audio. Please try again.');
  //               hasError = true;
  //             },
  //                 (uploadedFile) {
  //               audioUrl = uploadedFile.url;
  //               completedUploads++;
  //             },
  //           );
  //           if (hasError) return;
  //         }
  //       }
  //     }
  //     if (hasError) return;
  //
  //     // --------------------- 2. IMAGE UPLOAD ---------------------
  //     final List<String> imageUrls = [];
  //     print('Starting image upload - ${processedImages.length} images');
  //     for (final image in processedImages) {
  //       // Pause functionality
  //       while (UploadNotificationService.isPaused) {
  //         await Future.delayed(const Duration(milliseconds: 200));
  //       }
  //       if (UploadNotificationService.isCancelled) {
  //         UploadNotificationService.dismiss();
  //         return;
  //       }
  //       // if (UploadNotificationService.isCancelled) return;
  //
  //       if (image.path.startsWith('http')) {
  //         imageUrls.add(image.path);
  //         completedUploads++;
  //         continue;
  //       }
  //
  //       final Either<Failure, UploadedFile> uploadResult =
  //       await uploadFileUseCase(image.path,
  //       //     onProgress: (p) {
  //       //   final overall =
  //       //   ((completedUploads + p / 100) / totalUploads * 100).round().clamp(0, 99);
  //       //   UploadNotificationService.updateProgress(overall);
  //       // }
  //         onProgress: (p) => updateProgress(p),
  //       );
  //
  //       uploadResult.fold(
  //             (failure) {
  //           final message =
  //               failure.message ?? 'Failed to upload image. Please try again.';
  //           AppSnackbar.showError(message);
  //           hasError = true;
  //         },
  //             (uploadedFile) {
  //           imageUrls.add(uploadedFile.url);
  //           completedUploads++;
  //         },
  //       );
  //
  //       if (hasError) break;
  //     }
  //     if (hasError) return;
  //
  //     // --------------------- 3. VIDEO UPLOAD ---------------------
  //     final List<String> videoUrls = [];
  //     for (final video in videos) {
  //       while (UploadNotificationService.isPaused) {
  //         await Future.delayed(const Duration(milliseconds: 200));
  //       }
  //       // if (UploadNotificationService.isCancelled) return;
  //
  //       if (UploadNotificationService.isCancelled) {
  //         UploadNotificationService.dismiss();
  //         return;
  //       }
  //
  //       if (video.path.startsWith('http')) {
  //         videoUrls.add(video.path);
  //         completedUploads++;
  //         continue;
  //       }
  //
  //       final Either<Failure, UploadedFile> uploadResult =
  //       await uploadFileUseCase(video.path, onProgress: (p) => updateProgress(p));
  //
  //       uploadResult.fold(
  //             (failure) {
  //           final message =
  //               failure.message ?? 'Failed to upload video. Please try again.';
  //           AppSnackbar.showError(message);
  //           hasError = true;
  //         },
  //             (uploadedFile) {
  //           videoUrls.add(uploadedFile.url);
  //           completedUploads++;
  //         },
  //       );
  //       if (hasError) break;
  //     }
  //     if (hasError) return;
  //
  //     // --------------------- 4. EFFECT IMAGE UPLOAD ---------------------
  //     String? effectImageUrl = effectImage;
  //     if (effectImage != null && effectImage.isNotEmpty) {
  //       if (!effectImage.startsWith('http')) {
  //         while (UploadNotificationService.isPaused) {
  //           await Future.delayed(const Duration(milliseconds: 200));
  //         }
  //         // if (UploadNotificationService.isCancelled) return;
  //         if (UploadNotificationService.isCancelled) {
  //           UploadNotificationService.dismiss();
  //           return;
  //         }
  //         Either<Failure, String> uploadResult;
  //         if (effectImage.startsWith('assets/')) {
  //           uploadResult = await _uploadAssetImage(
  //             effectImage,
  //             uploadFileUseCase,
  //             onProgress: (p) => updateProgress(p),
  //           );
  //         } else {
  //           final result = await uploadFileUseCase(effectImage, onProgress: (p) => updateProgress(p));
  //           uploadResult = result.fold((f) => Left(f), (u) => Right(u.url));
  //         }
  //
  //         uploadResult.fold(
  //               (failure) {
  //             final message =
  //                 failure.message ?? 'Failed to upload effect image.';
  //             AppSnackbar.showError(message);
  //             hasError = true;
  //           },
  //               (url) {
  //             effectImageUrl = url;
  //             completedUploads++;
  //           },
  //         );
  //         if (hasError) return;
  //       }
  //     }
  //
  //     // --------------------- 5. FINALIZE POST ---------------------
  //     final String coverImage = imageUrls.isNotEmpty
  //         ? imageUrls.first
  //         : (videoUrls.isNotEmpty ? videoUrls.first : '');
  //     // final bool isEffectApplied = effectImageUrl != null && effectImageUrl.isNotEmpty;
  //     // Determine if effect is applied
  //     final bool isEffectApplied =
  //         effectImageUrl != null && effectImageUrl!.isNotEmpty;
  //
  //     final createReelUseCase = sl<CreateReel>();
  //     final String? safeEmotionTag = emotionTag;
  //     final bool hasEmotionTag =
  //         contentType == ContentType.emotions && safeEmotionTag != null && safeEmotionTag.isNotEmpty;
  //     final String emojiForPost =
  //     hasEmotionTag ? (emotionTagToEmoji[safeEmotionTag] ?? '😊') : '😊';
  //
  //     String postTitle = title ??
  //         (trimmedCaption.isNotEmpty
  //             ? trimmedCaption
  //             : (hasEmotionTag
  //             ? 'Feeling ${safeEmotionTag[0].toUpperCase()}${safeEmotionTag.substring(1)}'
  //             : ''));
  //     if (postTitle.isEmpty && textPostContent != null && contentType == ContentType.text) {
  //       try {
  //         final decoded = (jsonDecode(textPostContent) as List<dynamic>);
  //         if (decoded.isNotEmpty &&
  //             decoded.first is Map &&
  //             (decoded.first as Map)['text'] != null) {
  //           postTitle =
  //               ((decoded.first as Map)['text'] as String?)?.trim() ?? 'Text post';
  //         }
  //       } catch (_) {}
  //       if (postTitle.isEmpty) postTitle = 'Text post';
  //     }
  //
  //     final songsParam = audioUrl ?? selectedMusic;
  //     final songImageParam = audioBg ?? songImage;
  //
  //     final params = CreateReelParams(
  //       title: postTitle,
  //       description: description.isNotEmpty ? description : '',
  //       image: imageUrls,
  //       emoji: emojiForPost,
  //       videoUrl: videoUrls,
  //       coverImage: coverImage,
  //       status: true,
  //       reelType: 'Post',
  //       songs: songsParam,
  //       trackId: trackId,
  //       songImage: songImageParam,
  //       caption: trimmedCaption.isNotEmpty ? trimmedCaption : null,
  //       hashtag: hashtags.isNotEmpty ? hashtags : null,
  //       shareTo: shareTo,
  //       tagged: taggedUserIds,
  //       effectImage: effectImageUrl,
  //       effectName: effectName,
  //       isEffectApplied: isEffectApplied,
  //       voteEnabled: voteEnabled,
  //       voteOptions: voteOptions,
  //       voteExpiry: voteExpiry,
  //       contentType: contentType,
  //       challengeEffectName: challengeEffectName,
  //       emotionTag: emotionTag,
  //       moodBackground: moodBackground,
  //       location: _buildLocationGeoJson(location, locationLat, locationLng),
  //       link: link ?? '',
  //       isVisibility: isVisibility,
  //       textPostContent: textPostContent,
  //       policies: policies,
  //       allowComments: allowComments,
  //       allowReuseOfContent: allowReuseOfContent,
  //       contentDisclosureAds: contentDisclosureAds,
  //       alternativeText: alternativeText,
  //       aiGeneratedContent: aiGeneratedContent,
  //       identifySimilarProducts: identifySimilarProducts,
  //       allowVisualSearch: allowVisualSearch,
  //       saveToDevice: saveToDevice,
  //       saveWithWatermark: saveWithWatermark,
  //       audienceControl: audienceControl,
  //     );
  //     UploadNotificationService.updateProgress(100);
  //
  //
  //     final Either<Failure, Unit> createResult = await createReelUseCase(params);
  //
  //     createResult.fold(
  //           (failure) {
  //         String message;
  //         if (failure is ValidationFailure) {
  //           final validationFailure = failure;
  //           if (validationFailure.hasFieldError('title')) {
  //             message = 'Please add a title to your post';
  //           } else if (validationFailure.hasFieldError('description')) {
  //             message = 'Please add a description to your post';
  //           } else {
  //             message = validationFailure.getAllMessages();
  //             if (message.isEmpty || message == 'Validation error occurred') {
  //               message = 'Please check your post details and try again';
  //             }
  //           }
  //         } else {
  //           message = failure.message ?? 'Failed to create post. Please try again.';
  //         }
  //         AppSnackbar.showError(message);
  //       },
  //           (_) {
  //         if (context.mounted) {
  //           UploadNotificationService.dismissSuccess(
  //             message: ToastMessages.postPublished,
  //           );
  //         }
  //         if (context.mounted) {
  //           final timestamp = DateTime.now().millisecondsSinceEpoch;
  //           context.go('${AppRoutes.socialNavigation}?refresh=true&t=$timestamp');
  //         }
  //       },
  //     );
  //   } finally {
  //     // if (context.mounted) {
  //     //   // UploadNotificationService.dismiss();
  //     //
  //     // }
  //
  //     if (UploadNotificationService.isCancelled) {
  //       UploadNotificationService.dismiss();
  //     }
  //   }
  //
  // }

  /// Upload post in background (progress notification independent of page)
  static Future<void> submitPostInBackground({
    BuildContext? context,
    required List<SelectedImage> images,
    List<SelectedVideo> videos = const [],
    required String caption,
    required String hashtags,
    List<String>? shareTo,
    SocialReelProvider? reelProvider,
    String? pendingReelId,

    String? selectedMusic,
    String? trackId,
    String? songImage,
    String? effectImage,
    String? effectName,
    List<String>? taggedUserIds,
    List<Object>? businessTags,
    // required ValueNotifier<bool> isPostingNotifier,
    bool? voteEnabled,
    List<String>? voteOptions,
    String? voteExpiry,
    ContentType? contentType,
    String? title,
    String? challengeEffectName,
    String? emotionTag,
    String? moodBackground,
    String? emotionVisibility,
    String? audioPath,
    String? audioBg,
    String? location,
    double? locationLat,
    double? locationLng,
    String? link,
    bool isVisibility = true,
    String? textPostContent,
    String? policies,
    bool allowComments = true,
    bool allowReuseOfContent = true,
    bool contentDisclosureAds = false,
    String? alternativeText,
    bool aiGeneratedContent = false,
    bool identifySimilarProducts = false,
    bool allowVisualSearch = true,
    bool saveToDevice = false,
    bool saveWithWatermark = false,
    String audienceControl = 'public',
  }) async {
    final isEmotionPost = contentType == ContentType.emotions;
    final isTextPost = contentType == ContentType.text;
    final isAudioPost = audioPath != null && audioPath.isNotEmpty;
    var uploadSucceeded = false;

    // Frontend validation: require at least one image or video (except emotion-only, text-only, or audio-only posts)
    if (images.isEmpty &&
        videos.isEmpty &&
        !isEmotionPost &&
        !isTextPost &&
        !isAudioPost) {
      AppSnackbar.showError('Please select at least one image or a video.');
      if (pendingReelId != null) {
        reelProvider?.onPostUploadFailed(pendingReelId);
      }
      return;
    }

    final trimmedCaption = caption.trim();
    final trimmedTitle = title?.trim() ?? '';
    final trimmedHashtags = hashtags.trim();
    final description = CreateReelTextHelper.buildDescription(
      title: trimmedTitle,
      caption: trimmedCaption,
      hashtags: trimmedHashtags,
      voteQuestion: voteEnabled == true ? trimmedTitle : null,
      emotionTag: emotionTag,
      textPostContent: textPostContent,
    );
    final validationError = CreateReelTextHelper.validateForCreate(
      description: description,
      explicitTitle: trimmedTitle,
      caption: trimmedCaption,
    );
    if (validationError != null) {
      AppSnackbar.showError(validationError);
      if (pendingReelId != null) {
        reelProvider?.onPostUploadFailed(pendingReelId);
      }
      return;
    }

    UploadNotificationService.show(
      message: 'Uploading post...',
      onCancel: () async {
        UploadController.cancel();
        if (pendingReelId != null) {
          reelProvider?.onPostUploadFailed(pendingReelId);
        }
      },
    );

    try {
      // Copy original images
      final List<SelectedImage> processedImages = List.from(images);

      // For emotion-only posts with no media, use placeholder
      if (isEmotionPost && processedImages.isEmpty && videos.isEmpty) {
        final placeholderPath = await _createEmotionPlaceholderImage(
          emotionTag,
        );
        if (placeholderPath != null) {
          processedImages.add(
            SelectedImage(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              path: placeholderPath,
            ),
          );
        } else {
          AppSnackbar.showError(
            'Could not create mood card. Please try again.',
          );
          return;
        }
      }

      print('Processed images count: ${processedImages.length}');
      print('=== IMAGE PROCESSING COMPLETE ===');

      final uploadFileUseCase = sl<UploadFile>();
      bool hasError = false;

      // Audio posts upload the recording only — not the local FFmpeg preview video.
      final videosForUpload = isAudioPost
          ? <SelectedVideo>[]
          : List<SelectedVideo>.from(videos);

      // Count total uploads for progress
      int totalUploads = processedImages.length + videosForUpload.length;
      if (videosForUpload.isNotEmpty) totalUploads++;
      if (isAudioPost) totalUploads++;
      if (effectImage != null &&
          effectImage.isNotEmpty &&
          !effectImage.startsWith('http')) {
        totalUploads++;
      }
      totalUploads = totalUploads > 0 ? totalUploads : 1;

      int completedUploads = 0;
      void updateProgress(int filePercent) {
        final overall =
            ((completedUploads + filePercent / 100) / totalUploads * 100)
                .round()
                .clamp(0, 99);
        UploadNotificationService.updateProgress(overall);
      }

      // --------------------- 1. AUDIO UPLOAD ---------------------
      String? audioUrl;
      if (audioPath != null && audioPath.isNotEmpty) {
        if (UploadNotificationService.isCancelled) {
          // hasError = true;
          UploadNotificationService.dismiss();
          return;
        } else {
          final audioFile = File(audioPath);
          if (await audioFile.exists()) {
            final Either<Failure, UploadedFile> audioUploadResult =
                await uploadFileUseCase(
                  audioPath,
                  onProgress: (p) => updateProgress(p),
                );

            audioUploadResult.fold(
              (failure) {
                AppSnackbar.showError(
                  failure.message ??
                      'Failed to upload audio. Please try again.',
                );
                hasError = true;
              },
              (uploadedFile) {
                audioUrl = uploadedFile.url;
                completedUploads++;
              },
            );
            if (hasError) return;
          }
        }
      }
      if (hasError) return;

      // --------------------- 2. IMAGE UPLOAD ---------------------
      final List<String> imageUrls = [];
      print('Starting image upload - ${processedImages.length} images');
      for (final image in processedImages) {
        final imageFile = File(image.path);
        if (!await imageFile.exists()) {
          AppSnackbar.showError(
            'Photo file is missing. Please capture again and retry.',
          );
          hasError = true;
          break;
        }
        // Pause functionality
        while (UploadNotificationService.isPaused) {
          await Future.delayed(const Duration(milliseconds: 200));
        }
        if (UploadNotificationService.isCancelled) {
          UploadNotificationService.dismiss();
          return;
        }
        if (UploadController.isCancelled) {
          print("🚫 CANCELLED DURING IMAGE UPLOAD");
          return;
        }

        await UploadNotificationService.checkPauseCancel();

        // if (UploadNotificationService.isCancelled) return;

        final Either<Failure, UploadedFile>
        uploadResult = await uploadFileUseCase(
          image.path,
          //     onProgress: (p) {
          //   final overall =
          //   ((completedUploads + p / 100) / totalUploads * 100).round().clamp(0, 99);
          //   UploadNotificationService.updateProgress(overall);
          // }
          onProgress: (p) => updateProgress(p),
        );

        uploadResult.fold(
          (failure) {
            final message =
                failure.message ?? 'Failed to upload image. Please try again.';
            AppSnackbar.showError(message);
            hasError = true;
          },
          (uploadedFile) {
            imageUrls.add(uploadedFile.url);
            completedUploads++;
          },
        );

        if (hasError) break;
      }
      if (hasError) return;

      // --------------------- 3. VIDEO UPLOAD ---------------------
      final List<String> videoUrls = [];
      for (final video in videosForUpload) {
        final videoFile = File(video.path);
        if (!await videoFile.exists()) {
          AppSnackbar.showError(
            'Video file is missing. Please record again and retry.',
          );
          hasError = true;
          break;
        }

        while (UploadNotificationService.isPaused) {
          await Future.delayed(const Duration(milliseconds: 200));
        }
        // if (UploadNotificationService.isCancelled) return;

        if (UploadNotificationService.isCancelled) {
          UploadNotificationService.dismiss();
          return;
        }

        /// 🔥 ADD THIS
        if (UploadController.isCancelled) {
          print("🚫 CANCELLED DURING VIDEO UPLOAD");
          return;
        }

        await UploadNotificationService.checkPauseCancel();

        final Either<Failure, UploadedFile> uploadResult =
            await uploadFileUseCase(
              video.path,
              onProgress: (p) => updateProgress(p),
            );

        uploadResult.fold(
          (failure) {
            final message =
                failure.message ?? 'Failed to upload video. Please try again.';
            AppSnackbar.showError(message);
            hasError = true;
          },
          (uploadedFile) {
            videoUrls.add(uploadedFile.url);
            completedUploads++;
          },
        );
        if (hasError) break;
      }
      if (hasError) return;

      // --------------------- 3A. VIDEO COVER IMAGE UPLOAD ---------------------
      String? videoCoverImageUrl;
      if (videosForUpload.isNotEmpty) {
        final coverUploadResult =
            await CreatePostService._uploadVideoCoverImage(
              videosForUpload.first.path,
              uploadFileUseCase,
              onProgress: (p) => updateProgress(p),
            );
        coverUploadResult.fold(
          (failure) {
            AppSnackbar.showError(
              failure.message ?? 'Failed to upload the video cover image.',
            );
            hasError = true;
          },
          (url) {
            videoCoverImageUrl = url;
            completedUploads++;
          },
        );
      }
      if (hasError) return;

      // --------------------- 4. EFFECT IMAGE UPLOAD (optional — must not block post) ---------------------
      String? effectImageUrl =
          effectImage != null && effectImage.startsWith('http')
          ? effectImage
          : null;
      if (effectImage != null &&
          effectImage.isNotEmpty &&
          !effectImage.startsWith('http')) {
        if (UploadNotificationService.isCancelled) {
          UploadNotificationService.dismiss();
          return;
        }

        try {
          Either<Failure, String> uploadResult;
          if (effectImage.startsWith('assets/')) {
            uploadResult = await _uploadAssetImage(
              effectImage,
              uploadFileUseCase,
              onProgress: (p) => updateProgress(p),
            );
          } else {
            final result = await uploadFileUseCase(
              effectImage,
              onProgress: (p) => updateProgress(p),
            );
            uploadResult = result.fold((f) => Left(f), (u) => Right(u.url));
          }

          uploadResult.fold(
            (failure) {
              debugPrint(
                'Effect thumbnail upload failed (continuing post): '
                '${failure.message}',
              );
            },
            (url) {
              effectImageUrl = url;
              completedUploads++;
            },
          );
        } catch (e) {
          debugPrint('Effect thumbnail upload error (continuing post): $e');
        }
      }

      // --------------------- 5. FINALIZE POST ---------------------
      final String coverImage =
          videoCoverImageUrl ??
          (imageUrls.isNotEmpty
              ? imageUrls.first
              : (videoUrls.isNotEmpty ? videoUrls.first : ''));
      final bool isEffectApplied =
          (effectName != null && effectName.trim().isNotEmpty) ||
          (effectImageUrl != null && effectImageUrl!.isNotEmpty);

      final createReelUseCase = sl<CreateReel>();
      final String? safeEmotionTag = emotionTag;
      final bool hasEmotionTag =
          contentType == ContentType.emotions &&
          safeEmotionTag != null &&
          safeEmotionTag.isNotEmpty;
      final String emojiForPost = hasEmotionTag
          ? (emotionTagToEmoji[safeEmotionTag] ?? '😊')
          : '😊';

      final postTitle = CreateReelTextHelper.resolveApiTitle(
        explicitTitle: trimmedTitle,
        emotionTag: emotionTag,
        textPostContent: textPostContent,
        contentType: contentType,
      );

      final songsParam = audioUrl ?? selectedMusic;
      final audioBgHex = isAudioPost
          ? CreatePostService._songImageForAudioPost(audioBg)
          : null;
      final songImageParam = isAudioPost ? audioBgHex : (audioBg ?? songImage);

      final params = CreateReelParams(
        title: postTitle,
        description: description,
        image: imageUrls,
        emoji: emojiForPost,
        videoUrl: videoUrls,
        coverImage: coverImage,
        status: true,
        reelType: 'Post',
        postType: CreatePostService._postTypeForReel(
          isAudioPost: isAudioPost,
          videoUrls: videoUrls,
          imageUrls: imageUrls,
        ),
        songs: songsParam,
        trackId: trackId,
        songImage: songImageParam,
        caption: trimmedCaption.isNotEmpty ? trimmedCaption : null,
        hashtag: hashtags.isNotEmpty ? hashtags : null,
        shareTo: shareTo,
        tiktokOptions: CreatePostService._tiktokOptionsForShareTo(shareTo),
        tagged: taggedUserIds,
        businessTag: businessTags,
        effectImage: effectImageUrl,
        effectName: effectName,
        isEffectApplied: isEffectApplied,
        voteEnabled: voteEnabled,
        voteOptions: voteOptions,
        voteExpiry: voteExpiry,
        contentType: contentType,
        challengeEffectName: challengeEffectName,
        emotionTag: emotionTag,
        moodBackground: audioBgHex ?? moodBackground,
        location: await _buildLocationGeoJson(
          location,
          locationLat,
          locationLng,
        ),
        link: link ?? '',
        isVisibility: isVisibility,
        textPostContent: textPostContent,
        policies: policies,
        allowComments: allowComments,
        allowReuseOfContent: allowReuseOfContent,
        contentDisclosureAds: contentDisclosureAds,
        alternativeText: alternativeText,
        aiGeneratedContent: aiGeneratedContent,
        identifySimilarProducts: identifySimilarProducts,
        allowVisualSearch: allowVisualSearch,
        saveToDevice: saveToDevice,
        saveWithWatermark: saveWithWatermark,
        audienceControl: audienceControl,
      );
      UploadNotificationService.updateProgress(100);

      /// 🔥 ADD THIS BEFORE createReelUseCase
      if (UploadController.isCancelled) {
        print("🚫 CANCELLED BEFORE CREATE POST API");
        return;
      }

      final Either<Failure, Unit> createResult = await createReelUseCase(
        params,
      );

      await createResult.fold(
        (failure) async {
          String message;
          if (failure is ValidationFailure) {
            message = CreateReelTextHelper.messageForValidationFailure(failure);
          } else {
            message =
                failure.message ?? 'Failed to create post. Please try again.';
          }
          AppSnackbar.showError(message);
        },
        (_) async {
          uploadSucceeded = true;
          UploadNotificationService.dismiss();
          if (pendingReelId != null) {
            reelProvider?.removeOptimisticReel(pendingReelId);
          }
          unawaited(
            reelProvider?.syncFeedAfterPostCreated(
              pendingReelId: pendingReelId,
            ),
          );
        },
      );
    } finally {
      if (UploadController.isCancelled) {
        debugPrint('🚫 CANCELLED DURING UPLOAD');
      }

      await UploadNotificationService.checkPauseCancel();

      if (UploadNotificationService.isCancelled) {
        UploadNotificationService.dismiss();
      }

      if (!uploadSucceeded && pendingReelId != null) {
        reelProvider?.onPostUploadFailed(pendingReelId);
      }
    }
  }
}
