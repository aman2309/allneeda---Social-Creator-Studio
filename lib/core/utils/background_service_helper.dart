// import 'package:flutter/cupertino.dart';
// import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart';
//
// import 'dart:convert';
// import 'dart:io';
//
// import 'package:dartz/dartz.dart' hide State;
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:image/image.dart' as img;
// import 'package:go_router/go_router.dart';
// import 'package:mr_amani_customer_app/core/di/injection_container.dart';
// import 'package:mr_amani_customer_app/core/error/failures.dart';
// import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
// import 'package:mr_amani_customer_app/core/constants/toast_messages.dart';
// import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
// import 'package:mr_amani_customer_app/core/utils/upload_notification_service.dart';
// import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart';
// import 'package:mr_amani_customer_app/features/file_upload/domain/entities/uploaded_file.dart';
// import 'package:mr_amani_customer_app/features/file_upload/domain/usecases/upload_file.dart';
// import 'package:mr_amani_customer_app/features/reel_draft/data/models/reel_draft_model.dart';
// import 'package:mr_amani_customer_app/features/reel_draft/domain/usecases/create_reel_draft.dart';
// import 'package:mr_amani_customer_app/features/reel_draft/domain/usecases/update_reel_draft.dart';
// import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/models/social_create_models.dart';
// import 'package:mr_amani_customer_app/features/social_reels/data/models/create_reel_request_model.dart';
// import 'package:mr_amani_customer_app/features/social_reels/domain/repositories/social_reel_repository.dart';
// import 'package:mr_amani_customer_app/features/social_reels/domain/usecases/create_reel.dart';
// import 'package:mr_amani_customer_app/features/social_reels/domain/usecases/create_story.dart';
// import 'package:mr_amani_customer_app/features/social_reels/domain/usecases/update_reel.dart';
//
//
// class SubmitHelper {
//   /// Upload post in background (progress notification independent of page)
//   static Future<void> submitPostInBackground({
//     required BuildContext context,
//     required List<SelectedImage> images,
//     List<SelectedVideo> videos = const [],
//     required String caption,
//     required String hashtags,
//     String? selectedMusic,
//     String? trackId,
//     String? songImage,
//     String? effectImage,
//     String? effectName,
//     List<String>? taggedUserIds,
//     ContentType? contentType,
//     String? title,
//     String? emotionTag,
//     String? moodBackground,
//     String? audioPath,
//     String? audioBg,
//     String? location,
//     double? locationLat,
//     double? locationLng,
//     String? link,
//     bool isVisibility = true,
//     bool allowComments = true,
//     bool allowReuseOfContent = true,
//     bool contentDisclosureAds = false,
//     bool saveToDevice = false,
//     bool saveWithWatermark = false,
//     String audienceControl = 'public',
//   }) async {
//     final isEmotionPost = contentType == ContentType.emotions;
//     final isTextPost = contentType == ContentType.text;
//
//     // Basic validation
//     if (images.isEmpty && videos.isEmpty && !isEmotionPost && !isTextPost) {
//       AppSnackbar.showError('Please select at least one image or a video.');
//       return;
//     }
//
//     final trimmedCaption = caption.trim();
//
//     // Show progress notification
//     UploadNotificationService.show(message: 'Uploading post...');
//
//     try {
//       final List<SelectedImage> processedImages = List.from(images);
//
//       // Emotion placeholder
//       if (isEmotionPost && processedImages.isEmpty && videos.isEmpty) {
//         final placeholderPath = await _createEmotionPlaceholderImage(emotionTag);
//         if (placeholderPath != null) {
//           processedImages.add(
//             SelectedImage(
//               id: DateTime.now().millisecondsSinceEpoch.toString(),
//               path: placeholderPath,
//             ),
//           );
//         } else {
//           AppSnackbar.showError('Could not create mood card. Please try again.');
//           return;
//         }
//       }
//
//       final uploadFileUseCase = sl<UploadFile>();
//       int completedUploads = 0;
//       int totalUploads = processedImages.length + videos.length;
//       if (audioPath != null && audioPath.isNotEmpty) totalUploads++;
//       if (effectImage != null && effectImage.isNotEmpty && !effectImage.startsWith('http')) totalUploads++;
//       totalUploads = totalUploads > 0 ? totalUploads : 1;
//
//       void updateProgress(int filePercent) {
//         final overall = ((completedUploads + filePercent / 100) / totalUploads * 100)
//             .round()
//             .clamp(0, 99);
//         UploadNotificationService.updateProgress(overall);
//       }
//
//       bool hasError = false;
//       final List<String> imageUrls = [];
//       final List<String> videoUrls = [];
//       String? audioUrl;
//       String? effectImageUrl = effectImage;
//
//       // --------- AUDIO UPLOAD ---------
//       if (audioPath != null && audioPath.isNotEmpty) {
//         if (!UploadNotificationService.isCancelled) {
//           final audioFile = File(audioPath);
//           if (await audioFile.exists()) {
//             final result = await uploadFileUseCase(audioPath, onProgress: (p) => updateProgress(p));
//             result.fold(
//                   (failure) {
//                 AppSnackbar.showError(failure.message ?? 'Failed to upload audio.');
//                 hasError = true;
//               },
//                   (uploadedFile) {
//                 audioUrl = uploadedFile.url;
//                 completedUploads++;
//               },
//             );
//             if (hasError) return;
//           }
//         }
//       }
//
//       // --------- IMAGE UPLOAD ---------
//       for (final image in processedImages) {
//         while (UploadNotificationService.isPaused) {
//           await Future.delayed(const Duration(milliseconds: 200));
//         }
//         if (UploadNotificationService.isCancelled) return;
//
//         final result = await uploadFileUseCase(image.path, onProgress: (p) => updateProgress(p));
//         result.fold(
//               (failure) {
//             AppSnackbar.showError(failure.message ?? 'Failed to upload image.');
//             hasError = true;
//           },
//               (uploadedFile) {
//             imageUrls.add(uploadedFile.url);
//             completedUploads++;
//           },
//         );
//         if (hasError) return;
//       }
//
//       // --------- VIDEO UPLOAD ---------
//       for (final video in videos) {
//         while (UploadNotificationService.isPaused) {
//           await Future.delayed(const Duration(milliseconds: 200));
//         }
//         if (UploadNotificationService.isCancelled) return;
//
//         final result = await uploadFileUseCase(video.path, onProgress: (p) => updateProgress(p));
//         result.fold(
//               (failure) {
//             AppSnackbar.showError(failure.message ?? 'Failed to upload video.');
//             hasError = true;
//           },
//               (uploadedFile) {
//             videoUrls.add(uploadedFile.url);
//             completedUploads++;
//           },
//         );
//         if (hasError) return;
//       }
//
//       // --------- EFFECT IMAGE UPLOAD ---------
//       if (effectImage != null && effectImage.isNotEmpty && !effectImage.startsWith('http')) {
//         while (UploadNotificationService.isPaused) {
//           await Future.delayed(const Duration(milliseconds: 200));
//         }
//         if (UploadNotificationService.isCancelled) return;
//
//         final result = effectImage.startsWith('assets/')
//             ? await _uploadAssetImage(effectImage, uploadFileUseCase, onProgress: (p) => updateProgress(p))
//             : await uploadFileUseCase(effectImage, onProgress: (p) => updateProgress(p)).then(
//               (r) => r.fold((f) => Left(f), (u) => Right(u.url)),
//         );
//
//         result.fold(
//               (failure) {
//             AppSnackbar.showError(failure.message ?? 'Failed to upload effect image.');
//             hasError = true;
//           },
//               (url) {
//             effectImageUrl = url;
//             completedUploads++;
//           },
//         );
//         if (hasError) return;
//       }
//
//       // --------- CREATE POST ---------
//       final String coverImage = imageUrls.isNotEmpty
//           ? imageUrls.first
//           : (videoUrls.isNotEmpty ? videoUrls.first : '');
//
//       final createReelUseCase = sl<CreateReel>();
//       final params = CreateReelParams(
//         title: title ?? (trimmedCaption.isNotEmpty ? trimmedCaption : ''),
//         description: [trimmedCaption, hashtags].where((e) => e.isNotEmpty).join('\n'),
//         image: imageUrls,
//         videoUrl: videoUrls,
//         coverImage: coverImage,
//         songs: audioUrl ?? selectedMusic,
//         songImage: audioBg ?? songImage,
//         caption: trimmedCaption.isNotEmpty ? trimmedCaption : null,
//         hashtag: hashtags.isNotEmpty ? hashtags : null,
//         tagged: taggedUserIds,
//         effectImage: effectImageUrl,
//         effectName: effectName,
//         isEffectApplied: effectImageUrl != null && effectImageUrl.isNotEmpty,
//         status: true,
//         reelType: 'Post',
//         contentType: contentType,
//         location: _buildLocationGeoJson(location, locationLat, locationLng),
//         isVisibility: isVisibility,
//         allowComments: allowComments,
//         allowReuseOfContent: allowReuseOfContent,
//         contentDisclosureAds: contentDisclosureAds,
//         saveToDevice: saveToDevice,
//         saveWithWatermark: saveWithWatermark,
//         audienceControl: audienceControl,
//       );
//
//       final createResult = await createReelUseCase(params);
//       createResult.fold(
//             (failure) => UploadNotificationService.dismiss(), // dismiss on error
//             (_) => UploadNotificationService.dismissSuccess(message: ToastMessages.postPublished),
//       );
//     } catch (_) {
//       UploadNotificationService.dismiss();
//     }
//   }
// }
