import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/constants/toast_messages.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/watermark_util.dart';
import 'package:mr_amani_customer_app/core/widgets/download_progress_overlay.dart';
import 'package:mr_amani_customer_app/features/stripe_payment_social/domain/usecases/create_stripe_payment_intent.dart';
import 'package:mr_amani_customer_app/features/offline_media/data/services/offline_media_storage_service.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../../../services/permission_helper.dart';

class SocialMoreOptionsBottomSheet extends StatefulWidget {
  const SocialMoreOptionsBottomSheet({
    super.key,
    this.realPostId,
    this.qrCode,
    this.onSpeedChanged,
    this.currentSpeed = 1.0,
    /// When set, overrides reel lookup for showing Speed (hide for images).
    this.isVideoPost,
  });

  final int? realPostId;
  final String? qrCode;

  final ValueChanged<double>? onSpeedChanged;
  final double currentSpeed;
  final bool? isVideoPost;

  @override
  State<SocialMoreOptionsBottomSheet> createState() =>
      _SocialMoreOptionsBottomSheetState();
}

class _SocialMoreOptionsBottomSheetState
    extends State<SocialMoreOptionsBottomSheet> {
  late String _selectedSpeed;
  bool _captionsEnabled = true;
  bool _captionsHydratedFromProvider = false;

  @override
  void initState() {
    super.initState();
    _selectedSpeed = _formatSpeedLabel(widget.currentSpeed);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_captionsHydratedFromProvider) {
      _captionsHydratedFromProvider = true;
      _captionsEnabled = Provider.of<SocialReelProvider>(context, listen: false)
          .isReelCaptionsTranslationEnabled;
    }
  }

  String _formatSpeedLabel(double speed) {
    if (speed == 0.5) return '0.5x';
    if (speed == 1.0) return '1.0x';
    if (speed == 1.5) return '1.5x';
    if (speed == 2.0) return '2.0x';
    return '${speed}x';
  }

  /// Check if the current user owns this reel
  bool get _isCurrentUserOwner {
    if (widget.realPostId == null) return false;

    try {
      final reelProvider = Provider.of<SocialReelProvider>(
        context,
        listen: false,
      );
      final profileProvider = Provider.of<ProfileProvider>(
        context,
        listen: false,
      );

      final currentUserId = profileProvider.userProfile?.userId.toString();
      if (currentUserId == null) return false;

      // Find reel from list or single reel (e.g. when opened from single post page)
      Reel? reel;
      final inList = reelProvider.reels
          .where((r) => r.realPostId == widget.realPostId)
          .toList();
      if (inList.isNotEmpty) {
        reel = inList.first;
      } else if (reelProvider.singleReel?.realPostId == widget.realPostId) {
        reel = reelProvider.singleReel;
      }
      if (reel == null) return false;

      final reelCreatorId = reel.createdBy?.toString();
      return reelCreatorId != null && currentUserId == reelCreatorId;
    } catch (e) {
      debugPrint('Error checking if user owns reel: $e');
      return false;
    }
  }

  bool _reelIsVideo(Reel reel) {
    final postType = reel.postType?.trim().toLowerCase();
    if (postType == 'image') return false;
    if (postType == 'video') return reel.videoUrl.isNotEmpty;
    return reel.videoUrl.isNotEmpty && reel.image.isEmpty;
  }

  Reel? _findReel(SocialReelProvider reelProvider) {
    final inList = reelProvider.reels
        .where((r) => r.realPostId == widget.realPostId)
        .toList();
    if (inList.isNotEmpty) return inList.first;
    if (reelProvider.singleReel?.realPostId == widget.realPostId) {
      return reelProvider.singleReel;
    }
    return null;
  }

  /// True only for video posts — never for image posts.
  bool get _showSpeedControl {
    if (widget.isVideoPost != null) return widget.isVideoPost!;
    if (widget.realPostId == null) return false;

    try {
      final reelProvider = Provider.of<SocialReelProvider>(
        context,
        listen: false,
      );
      final reel = _findReel(reelProvider);
      if (reel == null) return false;
      return _reelIsVideo(reel);
    } catch (e) {
      debugPrint('Error checking if reel has video: $e');
      return false;
    }
  }

  /// Check if the current reel has music (trackId from Audius)
  bool get _hasMusic {
    if (widget.realPostId == null) return false;

    try {
      final reelProvider = Provider.of<SocialReelProvider>(
        context,
        listen: false,
      );

      Reel? reel;
      final inList = reelProvider.reels
          .where((r) => r.realPostId == widget.realPostId)
          .toList();
      if (inList.isNotEmpty) {
        reel = inList.first;
      } else if (reelProvider.singleReel?.realPostId == widget.realPostId) {
        reel = reelProvider.singleReel;
      }
      return reel?.trackId != null && reel!.trackId!.isNotEmpty;
    } catch (e) {
      debugPrint('Error checking if reel has music: $e');
      return false;
    }
  }

  Future<void> _saveForOffline(
    BuildContext context,
    SocialReelProvider reelProvider,
  ) async {
    try {
      Reel? reel;
      try {
        reel = reelProvider.reels
            .firstWhere((r) => r.realPostId == widget.realPostId);
      } catch (_) {
        if (reelProvider.singleReel?.realPostId == widget.realPostId) {
          reel = reelProvider.singleReel;
        }
      }

      if (reel == null) {
        if (context.mounted) {
          AppSnackbar.showError('Post not found');
        }
        return;
      }

      final storage = OfflineMediaStorageService.instance;
      final alreadySaved = await storage.isSavedForOffline(reel.realPostId!);
      if (alreadySaved) {
        AppSnackbar.showSuccess('Already saved for offline');
        navigatorKey.currentContext?.push(AppRoutes.socialDownloads);
        return;
      }

      if (context.mounted) {
        AppSnackbar.showSuccess('Saving for offline...');
      }

      final isVideo = reel.videoUrl.isNotEmpty;
      final mediaUrl = isVideo
          ? reel.videoUrl.first
          : (reel.image.isNotEmpty
                ? reel.image.first
                : (reel.coverImage.isNotEmpty ? reel.coverImage : null));

      if (mediaUrl == null || mediaUrl.isEmpty) {
        if (context.mounted) {
          AppSnackbar.showError('No media available to save');
        }
        return;
      }

      var viewCount = (reel.totalLike ?? 0) +
          (reel.totalShare ?? 0) +
          (reel.totalComment ?? 0);
      if (viewCount == 0) {
        viewCount = reel.totalLike ?? 0;
      }

      final saved = await storage.saveForOffline(
        realPostId: reel.realPostId!,
        isVideo: isVideo,
        mediaUrl: mediaUrl,
        thumbnailUrl: reel.coverImage.isNotEmpty
            ? reel.coverImage
            : (reel.image.isNotEmpty ? reel.image.first : ''),
        title: reel.caption ?? reel.title,
        creatorName: reel.senderName ?? '',
        viewCount: viewCount,
        durationSeconds: null,
      );

      if (saved != null) {
        AppSnackbar.showSuccess('Saved for offline viewing');
        navigatorKey.currentContext?.push(AppRoutes.socialDownloads);
      } else if (context.mounted) {
        AppSnackbar.showError('Failed to save for offline');
      }
    } catch (e) {
      debugPrint('Error saving for offline: $e');
      if (context.mounted) {
        AppSnackbar.showError(ToastMessages.genericError);
      }
    }
  }

  Future<String?> _showWhyPostBottomSheet(BuildContext context) async {
    final descriptionController = TextEditingController();
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (bottomSheetContext) =>
          _WhyPostBottomSheet(descriptionController: descriptionController),
    );
  }

  /// Runs Stripe payment flow for reel promotion. Returns paymentIntentId on
  /// success (to pass as payment_method_id to createPostToPromote), null on cancel/failure.
  Future<String?> _runPromotePaymentFlow(
    BuildContext context, {
    required double amount,
    required int reelId,
    required int promotionDays,
  }) async {
    try {
      final profileProvider =
          Provider.of<ProfileProvider>(context, listen: false);
      final userEmail =
          profileProvider.userProfile?.email ?? 'customer@example.com';

      final createPaymentIntent = di.sl<CreateStripePaymentIntent>();
      final createResult = await createPaymentIntent(
        CreateStripePaymentIntentParams(
          amount: amount,
          currency: 'USD',
          customerEmail: userEmail,
          metadata: {
            'type': 'reel_promotion',
            'reelId': reelId,
            'promotionDays': promotionDays,
          },
        ),
      );

      return createResult.fold(
        (failure) async {
          if (context.mounted) {
            AppSnackbar.showError(
              failure.message ?? 'Failed to create payment intent',
            );
          }
          return null;
        },
        (paymentIntentResponse) async {
          try {
            await Stripe.instance.initPaymentSheet(
              paymentSheetParameters: SetupPaymentSheetParameters(
                paymentIntentClientSecret:
                    paymentIntentResponse.data.clientSecret,
                merchantDisplayName: 'Mr. Amani',
                style: ThemeMode.system,
              ),
            );
            await Stripe.instance.presentPaymentSheet();
            return paymentIntentResponse.data.paymentIntentId;
          } on StripeException catch (e) {
            if (e.error.code != FailureCode.Canceled && context.mounted) {
              AppSnackbar.showError(
                e.error.message ?? 'Payment failed',
              );
            }
            return null;
          } catch (_) {
            return null;
          }
        },
      );
    } catch (e) {
      if (context.mounted) {
        AppSnackbar.showError(ToastMessages.genericError);
      }
      return null;
    }
  }

  Future<({int days, int amount})?> _showPromoteBottomSheet(
    BuildContext context,
  ) async {
    final daysController = TextEditingController(text: '3');
    final amountController = TextEditingController(text: '3');
    return showModalBottomSheet<({int days, int amount})>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (bottomSheetContext) => _PromoteReelBottomSheet(
        daysController: daysController,
        amountController: amountController,
      ),
    );
  }

  Future<void> _downloadMedia({
    required BuildContext context,
    required SocialReelProvider reelProvider,
    required int realPostId,
  }) async {
    try {
      // Find the reel from the provider's reels list
      Reel? reel;
      try {
        reel = reelProvider.reels.firstWhere((r) => r.realPostId == realPostId);
      } catch (e) {
        if (context.mounted) {
          AppSnackbar.showError('Reel not found');
        }
        return;
      }

      final String userName = reel.senderName ?? '';
      final String displayName = reel.senderName?? '';

      print("Name and display name=====================");
      print("Name =====================${userName}");

      // Determine if it's a video or image
      final bool isVideo = reel.videoUrl.isNotEmpty;
      final String? mediaUrl = isVideo
          ? reel.videoUrl.first
          : (reel.image.isNotEmpty
                ? reel.image.first
                : (reel.coverImage.isNotEmpty ? reel.coverImage : null));

      if (mediaUrl == null || mediaUrl.isEmpty) {
        if (context.mounted) {
          AppSnackbar.showError('No media available to download');
        }
        return;
      }

      if (context.mounted) {
        final hasStorage =
            await PermissionHelper.instance.requestStorageForDownload(
          context,
          featureName: 'downloading',
        );
        if (!hasStorage) return;
      }

      // Create cancel token for download
      final cancelToken = CancelToken();

      // Show download progress overlay with cancel button
      if (context.mounted) {
        DownloadProgressOverlay.show(context, cancelToken: cancelToken);
      }

      // Get download directory - use gallery-visible directories
      Directory? downloadDir;
      String? mediaType; // 'image' or 'video' for scanner

      if (Platform.isAndroid) {
        try {
          // Use DCIM directory for gallery visibility
          final dcimPath = '/storage/emulated/0/DCIM';
          final dcimDir = Directory(dcimPath);

          if (await dcimDir.exists()) {
            // Create app-specific subfolder in DCIM
            final appFolder = isVideo ? 'MrAmani_Videos' : 'MrAmani_Photos';
            downloadDir = Directory('$dcimPath/$appFolder');
            mediaType = isVideo ? 'video' : 'image';

            if (!await downloadDir.exists()) {
              downloadDir = await downloadDir.create(recursive: true);
            }
          } else {
            // Fallback: Try Pictures/Movies directories
            if (isVideo) {
              final moviesPath = '/storage/emulated/0/Movies';
              final moviesDir = Directory(moviesPath);
              if (await moviesDir.exists()) {
                downloadDir = Directory('$moviesPath/MrAmani');
                if (!await downloadDir.exists()) {
                  downloadDir = await downloadDir.create(recursive: true);
                }
              }
            } else {
              final picturesPath = '/storage/emulated/0/Pictures';
              final picturesDir = Directory(picturesPath);
              if (await picturesDir.exists()) {
                downloadDir = Directory('$picturesPath/MrAmani');
                if (!await downloadDir.exists()) {
                  downloadDir = await downloadDir.create(recursive: true);
                }
              }
            }

            mediaType = isVideo ? 'video' : 'image';
          }

          // If still no directory, fallback to external storage
          if (downloadDir == null) {
            final externalDir = await getExternalStorageDirectory();
            if (externalDir != null) {
              downloadDir = Directory(
                '${externalDir.path}/${isVideo ? "Videos" : "Pictures"}',
              );
              if (!await downloadDir.exists()) {
                downloadDir = await downloadDir.create(recursive: true);
              }
            }
          }
        } catch (e) {
          debugPrint(
            'Error accessing gallery directories, using app storage: $e',
          );
          // Fallback to app's external storage
          final externalDir = await getExternalStorageDirectory();
          if (externalDir != null) {
            downloadDir = Directory(
              '${externalDir.path}/${isVideo ? "Videos" : "Pictures"}',
            );
            if (!await downloadDir.exists()) {
              downloadDir = await downloadDir.create(recursive: true);
            }
          }
        }
      } else {
        // For iOS, use app documents directory
        final appDocDir = await getApplicationDocumentsDirectory();
        downloadDir = Directory('${appDocDir.path}/Downloads');
        if (!await downloadDir.exists()) {
          downloadDir = await downloadDir.create(recursive: true);
        }
      }

      if (downloadDir == null) {
        if (context.mounted) {
          DownloadProgressOverlay.dismiss();
          AppSnackbar.showError(ToastMessages.downloadDirectoryError);
        }
        return;
      }

      // Generate file name
      final extension = isVideo
          ? (mediaUrl.contains('.mp4')
                ? '.mp4'
                : (mediaUrl.contains('.mov') ? '.mov' : '.mp4'))
          : (mediaUrl.contains('.jpg') || mediaUrl.contains('.jpeg')
                ? '.jpg'
                : (mediaUrl.contains('.png') ? '.png' : '.jpg'));
      final fileName =
          'reel_${realPostId}_${DateTime.now().millisecondsSinceEpoch}$extension';
      final filePath = '${downloadDir.path}/$fileName';

      // Download file using Dio
      final dio = Dio();
      try {
        await dio.download(
          mediaUrl,
          filePath,
          cancelToken: cancelToken,
          onReceiveProgress: (received, total) {
            if (total != -1) {
              final progress = (received / total * 100).round();
              DownloadProgressOverlay.updateProgress(progress);
            }
          },
        );
      } on DioException catch (e) {
        if (e.type == DioExceptionType.cancel) {
          if (context.mounted) DownloadProgressOverlay.dismiss();
          return;
        }
        rethrow;
      }

      // Ensure overlay shows complete and will auto-dismiss (before watermarking)
      DownloadProgressOverlay.updateProgress(100);

      // Apply watermark to the downloaded media
      final File downloadedFile = File(filePath);
      // final File? watermarkedFile = await WatermarkUtil.applyWatermark(
      //   downloadedFile,
      //   isVideo,
      // );
      final File? watermarkedFile = await WatermarkUtil.applyWatermark(
        downloadedFile,
        isVideo,
        userName: userName,
        displayName: displayName,
      );

      // Use watermarked file if available, otherwise use original
      final File finalFile = watermarkedFile ?? downloadedFile;
      final String finalFilePath = finalFile.path;

      // Clean up the original file if watermarking created a new file
      if (watermarkedFile != null && watermarkedFile.path != filePath) {
        try {
          await downloadedFile.delete();
          debugPrint('Cleaned up original file after watermarking');
        } catch (e) {
          debugPrint('Failed to clean up original file: $e');
        }
      }

      // Refresh media scanner on Android so the file appears in gallery
      if (Platform.isAndroid) {
        try {
          // Multiple approaches to ensure media scanner picks up the file

          // Method 1: Standard media scanner broadcast
          await Process.run('am', [
            'broadcast',
            '-a',
            'android.intent.action.MEDIA_SCANNER_SCAN_FILE',
            '-d',
            'file://$finalFilePath',
          ]);

          // Method 2: Also try the newer media scanner for specific file types
          if (mediaType == 'image') {
            await Process.run('am', [
              'broadcast',
              '-a',
              'android.intent.action.MEDIA_SCANNER_SCAN_FILE',
              '-d',
              'file://$finalFilePath',
              '--user',
              '0',
            ]);
          } else if (mediaType == 'video') {
            await Process.run('am', [
              'broadcast',
              '-a',
              'android.intent.action.MEDIA_SCANNER_SCAN_FILE',
              '-d',
              'file://$finalFilePath',
              '--user',
              '0',
            ]);
          }

          // Method 3: Try to trigger a general media scan
          try {
            await Process.run('am', [
              'broadcast',
              '-a',
              'android.intent.action.MEDIA_MOUNTED',
              '-d',
              'file:///storage/emulated/0',
            ]);
          } catch (e) {
            // This might fail on newer Android versions, which is okay
            debugPrint(
              'General media scan failed (expected on newer Android): $e',
            );
          }

          debugPrint(
            'Media scanner notified for file: $finalFilePath (type: $mediaType)',
          );
        } catch (e) {
          debugPrint('Could not refresh media scanner: $e');
        }
      }

      // Dismiss overlay and show success snackbar with Open action
      if (context.mounted) {
        DownloadProgressOverlay.dismiss();
        _showDownloadSuccessSnackbar(
          context: context,
          filePath: finalFilePath,
          isVideo: isVideo,
        );
      }
    } catch (e) {
      debugPrint('Error downloading media: $e');
      if (context.mounted) {
        DownloadProgressOverlay.dismiss();
        AppSnackbar.showError(ToastMessages.downloadError);
      }
      rethrow;
    }
  }

  void _showDownloadSuccessSnackbar({
    required BuildContext context,
    required String filePath,
    required bool isVideo,
  }) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_outline, color: Colors.white, size: 20.w),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                isVideo
                    ? 'Video saved to gallery successfully'
                    : 'Photo saved to gallery successfully',
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16.w),
        duration: const Duration(seconds: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        action: SnackBarAction(
          label: 'Open',
          textColor: Colors.white,
          onPressed: () async {
            try {
              final file = File(filePath);
              if (await file.exists()) {
                final result = await OpenFile.open(filePath);
                if (result.type != ResultType.done) {
                  if (context.mounted) {
                    AppSnackbar.showError('Unable to open file');
                  }
                }
              } else {
                if (context.mounted) {
                  AppSnackbar.showError('File not found');
                }
              }
            } catch (e) {
              debugPrint('Error opening file: $e');
              if (context.mounted) {
                AppSnackbar.showError('Unable to open file');
              }
            }
          },
        ),
      ),
    );
  }
  // @override
  // Widget build(BuildContext context) {
  //   return Container(
  //     decoration: BoxDecoration(
  //       color: const Color(0xFF111111),
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
  //     ),
  //     child: Column(
  //       mainAxisSize: MainAxisSize.min,
  //       children: [
  //         // Drag handle
  //         Container(
  //           margin: EdgeInsets.only(top: 6.5.h),
  //           width: 40.w,
  //           height: 4.h,
  //           decoration: BoxDecoration(
  //             color: const Color(0xFF9B9B9B),
  //             borderRadius: BorderRadius.circular(4.r),
  //           ),
  //         ),
  //
  //         // Top section container
  //         Container(
  //           margin: EdgeInsets.only(top: 15.h, left: 10.w, right: 10.w),
  //           decoration: BoxDecoration(
  //             color: const Color(0xFF353536),
  //             borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
  //           ),
  //           padding: EdgeInsets.symmetric(horizontal: 26.w, vertical: 15.h),
  //           child: Column(
  //             children: [
  //               // _OptionItem(
  //               //   icon: Icons.download_outlined,
  //               //   label: 'Download',
  //               //   onTap: () async {
  //               //     // Get provider reference BEFORE popping
  //               //     SocialReelProvider? reelProvider;
  //               //     if (widget.realPostId != null) {
  //               //       try {
  //               //         reelProvider = Provider.of<SocialReelProvider>(
  //               //           context,
  //               //           listen: false,
  //               //         );
  //               //       } catch (e) {
  //               //         debugPrint('Error getting provider: $e');
  //               //       }
  //               //     }
  //               //
  //               //     Navigator.of(context).pop();
  //               //
  //               //     // Download media if realPostId is provided
  //               //     if (widget.realPostId != null && reelProvider != null) {
  //               //       try {
  //               //         // await _downloadMedia(
  //               //         //   context: context,
  //               //         //   reelProvider: reelProvider,
  //               //         //   realPostId: widget.realPostId!,
  //               //         // );
  //               //         bool hasPermission = await checkAndRequestPermission();
  //               //
  //               //         if (!hasPermission) {
  //               //           AppSnackbar.showError("Storage permission required");
  //               //           return;
  //               //         }
  //               //
  //               //         await _downloadMedia(
  //               //           context: context,
  //               //           reelProvider: reelProvider,
  //               //           realPostId: widget.realPostId!,
  //               //         );
  //               //
  //               //       } catch (e) {
  //               //         debugPrint('Error downloading media: $e');
  //               //         if (context.mounted) {
  //               //           AppSnackbar.showError(
  //               //             'Failed to download media: ${e.toString()}',
  //               //           );
  //               //         }
  //               //       }
  //               //     } else {
  //               //       if (context.mounted) {
  //               //         AppSnackbar.showError(ToastMessages.downloadError);
  //               //       }
  //               //     }
  //               //   },
  //               // ),
  //               _OptionItem(
  //                 icon: Icons.download_outlined,
  //                 label: 'Download',
  //                 onTap: () async {
  //                   SocialReelProvider? reelProvider;
  //
  //                   if (widget.realPostId != null) {
  //                     try {
  //                       reelProvider = Provider.of<SocialReelProvider>(
  //                         context,
  //                         listen: false,
  //                       );
  //                     } catch (e) {
  //                       debugPrint('Error getting provider: $e');
  //                     }
  //                   }
  //
  //                   Navigator.of(context).pop();
  //
  //                   if (widget.realPostId != null && reelProvider != null) {
  //                     try {
  //                       // ✅ ANDROID 13+ SAFE PERMISSION (NO HELPER IMPACT)
  //                       final status = await Permission.photos.request();
  //
  //                       if (!(status.isGranted ||
  //                           status.isLimited ||
  //                           status.isProvisional ||
  //                           status.isRestricted)) {
  //
  //                         if (status.isPermanentlyDenied) {
  //                           openAppSettings();
  //                         } else {
  //                           AppSnackbar.showError("Storage permission required");
  //                         }
  //                         return;
  //                       }
  //                       print("Name For download >>>>>>>>>>>${widget}");
  //
  //                       // // ✅ DOWNLOAD
  //                       await _downloadMedia(
  //                         context: context,
  //                         reelProvider: reelProvider,
  //                         realPostId: widget.realPostId!,
  //
  //                       );
  //
  //                     } catch (e) {
  //                       debugPrint('Error downloading media: $e');
  //                       if (context.mounted) {
  //                         AppSnackbar.showError(
  //                           'Failed to download media: ${e.toString()}',
  //                         );
  //                       }
  //                     }
  //                   } else {
  //                     if (context.mounted) {
  //                       AppSnackbar.showError(ToastMessages.downloadError);
  //                     }
  //                   }
  //                 },
  //               ),
  //
  //               SizedBox(height: 13.h),
  //               _OptionItem(
  //                 icon: Icons.refresh,
  //                 label: 'Remix',
  //                 onTap: () {
  //                   Navigator.of(context).pop();
  //                   context.push(AppRoutes.socialRemix);
  //                 },
  //               ),
  //
  //               SizedBox(height: 13.h),
  //               _OptionItem(
  //                 icon: Icons.heart_broken,
  //                 label: 'Not interested',
  //                 onTap: () async {
  //                   // Get provider reference BEFORE popping
  //                   SocialReelProvider? reelProvider;
  //                   if (widget.realPostId != null) {
  //                     try {
  //                       reelProvider = Provider.of<SocialReelProvider>(
  //                         context,
  //                         listen: false,
  //                       );
  //                     } catch (e) {
  //                       debugPrint('Error getting provider: $e');
  //                     }
  //                   }
  //
  //                   Navigator.of(context).pop();
  //
  //                   // Call API if realPostId is provided
  //                   if (widget.realPostId != null && reelProvider != null) {
  //                     try {
  //                       await reelProvider.markNotInterestedPost(
  //                         realPostId: widget.realPostId!,
  //                       );
  //                     } catch (e) {
  //                       // Error handling is done in the provider
  //                       debugPrint('Error marking post as not interested: $e');
  //                     }
  //                   }
  //                 },
  //               ),
  //
  //               SizedBox(height: 13.h),
  //               // Show delete option only if current user owns the post
  //               if (_isCurrentUserOwner) ...[
  //                 _OptionItem(
  //                   icon: Icons.delete_outline,
  //                   label: 'Delete',
  //                   onTap: () async {
  //                     // Show confirmation dialog
  //                     final shouldDelete = await showDialog<bool>(
  //                       context: context,
  //                       builder: (dialogContext) => AlertDialog(
  //                         backgroundColor: const Color(0xFF1A1A1A),
  //                         title: Text(
  //                           'Delete Post',
  //                           style: AppTypography.bodyLarge.copyWith(
  //                             color: Colors.white,
  //                             fontWeight: FontWeight.w600,
  //                           ),
  //                         ),
  //                         content: Text(
  //                           'Are you sure you want to delete this post? This action cannot be undone.',
  //                           style: AppTypography.bodyMedium.copyWith(
  //                             color: Colors.white70,
  //                           ),
  //                         ),
  //                         actions: [
  //                           TextButton(
  //                             onPressed: () =>
  //                                 Navigator.of(dialogContext).pop(false),
  //                             child: Text(
  //                               'Cancel',
  //                               style: AppTypography.bodyMedium.copyWith(
  //                                 color: Colors.white70,
  //                               ),
  //                             ),
  //                           ),
  //                           TextButton(
  //                             onPressed: () =>
  //                                 Navigator.of(dialogContext).pop(true),
  //                             child: Text(
  //                               'Delete',
  //                               style: AppTypography.bodyMedium.copyWith(
  //                                 color: Colors.red,
  //                                 fontWeight: FontWeight.w600,
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     );
  //
  //                     if (shouldDelete == true && widget.realPostId != null) {
  //                       // Get provider reference
  //                       SocialReelProvider? reelProvider;
  //                       try {
  //                         reelProvider = Provider.of<SocialReelProvider>(
  //                           context,
  //                           listen: false,
  //                         );
  //                       } catch (e) {
  //                         debugPrint('Error getting provider: $e');
  //                       }
  //
  //                       Navigator.of(context).pop(); // Close bottom sheet
  //
  //                       // Call delete API with optimistic update
  //                       if (reelProvider != null) {
  //                         try {
  //                           // Find the reel to get its ID for deletion
  //                           final reel = reelProvider.reels.firstWhere(
  //                             (r) => r.realPostId == widget.realPostId,
  //                           );
  //
  //                           // Optimistic update: remove from local list immediately
  //                           reelProvider.removeReelLocally(reel.id);
  //                           debugPrint(
  //                             'Optimistically removed reel ${reel.id} from local list',
  //                           );
  //
  //                           // Call API in background
  //                           final success = await reelProvider.deleteReel(
  //                             reelId: reel.id,
  //                             isVideo: reel.videoUrl.isNotEmpty,
  //                           );
  //
  //                           if (!success) {
  //                             debugPrint(
  //                               'Delete API failed, but reel was already removed optimistically',
  //                             );
  //                             // Note: Since we removed it optimistically, we can't easily rollback
  //                             // The UI will show the updated state, and user can refresh if needed
  //                           }
  //                         } catch (e) {
  //                           debugPrint('Error deleting reel: $e');
  //                           if (context.mounted) {
  //                             AppSnackbar.showError(ToastMessages.genericError);
  //                           }
  //                           // Note: Since we removed it optimistically, we can't easily rollback
  //                           // The UI will show the updated state, and user can refresh if needed
  //                         }
  //                       }
  //                     }
  //                   },
  //                 ),
  //                 SizedBox(height: 13.h),
  //               ],
  //               // Show report option only for other users' posts (not own post)
  //               if (!_isCurrentUserOwner) ...[
  //                 _OptionItem(
  //                   icon: Icons.flag_outlined,
  //                   label: 'Report',
  //                   onTap: () async {
  //                     // Get provider reference BEFORE popping
  //                     SocialReelProvider? reelProvider;
  //                     if (widget.realPostId != null) {
  //                       try {
  //                         reelProvider = Provider.of<SocialReelProvider>(
  //                           context,
  //                           listen: false,
  //                         );
  //                       } catch (e) {
  //                         debugPrint('Error getting provider: $e');
  //                       }
  //                     }
  //
  //                     Navigator.of(context).pop();
  //
  //                     // Show report bottom sheet if realPostId is provided
  //                     if (widget.realPostId != null && reelProvider != null) {
  //                       final description = await _showReportBottomSheet(
  //                         context,
  //                       );
  //                       if (description != null && description.isNotEmpty) {
  //                         try {
  //                           await reelProvider.createReelReport(
  //                             realPostId: widget.realPostId!,
  //                             description: description,
  //                           );
  //                         } catch (e) {
  //                           // Error handling is done in the provider
  //                           debugPrint('Error creating reel report: $e');
  //                         }
  //                       }
  //                     }
  //                   },
  //                 ),
  //                 SizedBox(height: 13.h),
  //               ],
  //             ],
  //           ),
  //         ),
  //
  //         // Divider
  //         Container(
  //           margin: EdgeInsets.symmetric(vertical: 15.h),
  //           height: 1.h,
  //           color: const Color(0xFF353536),
  //         ),
  //
  //         // Bottom section container
  //         Container(
  //           margin: EdgeInsets.only(
  //             top: 15.h,
  //             left: 10.w,
  //             right: 10.w,
  //             bottom: 10.h,
  //           ),
  //           decoration: BoxDecoration(
  //             color: const Color(0xFF353536),
  //             borderRadius: BorderRadius.vertical(
  //               bottom: Radius.circular(20.r),
  //               top: Radius.circular(20.r),
  //             ),
  //           ),
  //           padding: EdgeInsets.symmetric(horizontal: 26.w, vertical: 15.h),
  //           child: Column(
  //             children: [
  //               // Speed option with selector - show for video and/or music posts
  //               if (_hasVideo || _hasMusic) ...[
  //                 _SpeedOption(
  //                   selectedSpeed: _selectedSpeed,
  //                   onSpeedChanged: (speed) {
  //                     setState(() {
  //                       _selectedSpeed = speed;
  //                       // Convert speed string to double and notify parent
  //                       final speedValue = double.parse(
  //                         speed.replaceAll('x', ''),
  //                       );
  //                       widget.onSpeedChanged?.call(speedValue);
  //                     });
  //                   },
  //                 ),
  //                 SizedBox(height: 13.h),
  //               ],
  //               _OptionItem(
  //                 icon: Icons.aspect_ratio_outlined,
  //                 label: 'Clear display',
  //                 onTap: () {
  //                   final reelProvider = Provider.of<SocialReelProvider>(
  //                     context,
  //                     listen: false,
  //                   );
  //                   Navigator.of(context).pop();
  //                   reelProvider.setClearDisplayMode(true);
  //                 },
  //               ),
  //               SizedBox(height: 13.h),
  //               _OptionItem(
  //                 icon: Icons.cloud_off_outlined,
  //                 label: 'Offline watching',
  //                 onTap: () async {
  //                   SocialReelProvider? reelProvider;
  //                   if (widget.realPostId != null) {
  //                     try {
  //                       reelProvider = Provider.of<SocialReelProvider>(
  //                         context,
  //                         listen: false,
  //                       );
  //                     } catch (e) {
  //                       debugPrint('Error getting provider: $e');
  //                     }
  //                   }
  //
  //                   Navigator.of(context).pop();
  //
  //                   if (widget.realPostId == null || reelProvider == null) {
  //                     if (context.mounted) {
  //                       AppSnackbar.showError(ToastMessages.genericError);
  //                     }
  //                     return;
  //                   }
  //
  //                   await _saveForOffline(context, reelProvider);
  //                 },
  //               ),
  //               SizedBox(height: 13.h),
  //               _OptionItem(
  //                 icon: Icons.closed_caption_outlined,
  //                 label: 'Captions and translation',
  //                 onTap: () {
  //                   Navigator.of(context).pop();
  //                   // Handle captions
  //                 },
  //               ),
  //               SizedBox(height: 13.h),
  //               _OptionItem(
  //                 icon: Icons.picture_in_picture_outlined,
  //                 label: 'Picture-in-Picture',
  //                 onTap: () async {
  //                   // Get provider reference BEFORE popping
  //                   SocialReelProvider? reelProvider;
  //                   if (widget.realPostId != null) {
  //                     try {
  //                       reelProvider = Provider.of<SocialReelProvider>(
  //                         context,
  //                         listen: false,
  //                       );
  //                     } catch (e) {
  //                       debugPrint('Error getting provider: $e');
  //                     }
  //                   }
  //
  //                   Navigator.of(context).pop();
  //
  //                   if (!context.mounted) return;
  //
  //                   if (widget.realPostId == null || reelProvider == null) {
  //                     AppSnackbar.showError(
  //                       'Unable to start Picture-in-Picture for this post',
  //                     );
  //                     return;
  //                   }
  //
  //                   final success = reelProvider.startPictureInPicture(
  //                     realPostId: widget.realPostId!,
  //                   );
  //
  //                   if (!success) {
  //                     AppSnackbar.showError(
  //                       'Unable to start Picture-in-Picture. Please try again.',
  //                     );
  //                   } else {
  //                     AppSnackbar.showSuccess(
  //                       'Picture-in-Picture started',
  //                     );
  //                   }
  //                 },
  //               ),
  //               SizedBox(height: 13.h),
  //               _OptionItem(
  //                 icon: Icons.help_outline,
  //                 label: 'Why this post',
  //                 onTap: () async {
  //                   // Get provider reference BEFORE popping
  //                   SocialReelProvider? reelProvider;
  //                   if (widget.realPostId != null) {
  //                     try {
  //                       reelProvider = Provider.of<SocialReelProvider>(
  //                         context,
  //                         listen: false,
  //                       );
  //                     } catch (e) {
  //                       debugPrint('Error getting provider: $e');
  //                     }
  //                   }
  //
  //                   Navigator.of(context).pop();
  //
  //                   // Show why post bottom sheet if realPostId is provided
  //                   if (widget.realPostId != null && reelProvider != null) {
  //                     final description = await _showWhyPostBottomSheet(
  //                       context,
  //                     );
  //                     if (description != null && description.isNotEmpty) {
  //                       try {
  //                         await reelProvider.createReelWhyPost(
  //                           realPostId: widget.realPostId!,
  //                           description: description,
  //                         );
  //                       } catch (e) {
  //                         // Error handling is done in the provider
  //                         debugPrint('Error creating reel why post: $e');
  //                       }
  //                     }
  //                   }
  //                 },
  //               ),
  //               SizedBox(height: 13.h),
  //               _OptionItem(
  //                 icon: Icons.trending_up,
  //                 label: 'Promote',
  //                 onTap: () async {
  //                   SocialReelProvider? reelProvider;
  //                   if (widget.realPostId != null) {
  //                     try {
  //                       reelProvider = Provider.of<SocialReelProvider>(
  //                         context,
  //                         listen: false,
  //                       );
  //                     } catch (e) {
  //                       debugPrint('Error getting provider: $e');
  //                     }
  //                   }
  //
  //                   // Show promote sheet first (don't pop - context must stay valid for payment + API)
  //                   if (widget.realPostId != null && reelProvider != null) {
  //                     final result = await _showPromoteBottomSheet(context);
  //                     if (result != null && context.mounted) {
  //                       try {
  //                         final paymentId = await _runPromotePaymentFlow(
  //                           context,
  //                           amount: result.amount.toDouble(),
  //                           reelId: widget.realPostId!,
  //                           promotionDays: result.days,
  //                         );
  //                         if (paymentId != null && context.mounted) {
  //                           await reelProvider.createPostToPromote(
  //                             reelId: widget.realPostId!,
  //                             promotionDays: result.days,
  //                             promotionAmount: result.amount,
  //                             referenceNumber:
  //                                 'REF${DateTime.now().millisecondsSinceEpoch}',
  //                             paymentMethodId: paymentId,
  //                           );
  //                         }
  //                       } catch (e) {
  //                         debugPrint('Error promoting reel: $e');
  //                         if (context.mounted) {
  //                           AppSnackbar.showError(
  //                             'Failed to promote reel: ${e.toString()}',
  //                           );
  //                         }
  //                       }
  //                     }
  //                     // Close more options only after payment + promote flow completes
  //                     if (context.mounted) {
  //                       Navigator.of(context).pop();
  //                     }
  //                   } else {
  //                     Navigator.of(context).pop();
  //                     AppSnackbar.showError(
  //                       'Unable to promote - reel not found',
  //                     );
  //                   }
  //                 },
  //               ),
  //               SizedBox(height: 10.h),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  Future<void> _handleDeleteTap() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text(
          'Delete Post',
          style: AppTypography.bodyLarge.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this post? This action cannot be undone.',
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white70,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'Cancel',
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white70,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'Delete',
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (shouldDelete != true || widget.realPostId == null) return;

    SocialReelProvider? reelProvider;
    try {
      reelProvider = Provider.of<SocialReelProvider>(
        context,
        listen: false,
      );
    } catch (e) {
      debugPrint('Error getting provider: $e');
    }

    if (!mounted) return;
    Navigator.of(context).pop();

    if (reelProvider == null) return;

    try {
      final reel = reelProvider.reels.firstWhere(
        (r) => r.realPostId == widget.realPostId,
      );

      reelProvider.removeReelLocally(reel.id);

      final success = await reelProvider.deleteReel(
        reelId: reel.id,
        isVideo: reel.videoUrl.isNotEmpty,
      );

      if (!success) {
        debugPrint(
          'Delete API failed, but reel was already removed optimistically',
        );
      }
    } catch (e) {
      debugPrint('Error deleting reel: $e');
      if (mounted) {
        AppSnackbar.showError(ToastMessages.genericError);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildDragHandle(),
          _buildFigmaLayout(),
        ],
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      margin: EdgeInsets.only(top: 6.5.h),
      width: 40.w,
      height: 4.h,
      decoration: BoxDecoration(
        color: const Color(0xFF9B9B9B),
        borderRadius: BorderRadius.circular(4.r),
      ),
    );
  }

  /// Figma menu layout (Download → Report, divider, Speed → Remix).
  Widget _buildFigmaLayout() {
    final isNotInterested = widget.realPostId != null &&
        Provider.of<SocialReelProvider>(context)
            .isNotInterested(widget.realPostId!);

    return Container(
      margin: EdgeInsets.only(top: 15.h, left: 10.w, right: 10.w, bottom: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20.r),
          bottom: Radius.circular(20.r),
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 26.w, vertical: 15.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _OptionItem(
            icon: Icons.download_outlined,
            label: 'Download',
            onTap: () async {
              SocialReelProvider? reelProvider;
              if (widget.realPostId != null) {
                try {
                  reelProvider = Provider.of<SocialReelProvider>(
                    context,
                    listen: false,
                  );
                } catch (e) {
                  debugPrint('Error getting provider: $e');
                }
              }

              Navigator.of(context).pop();

              if (widget.realPostId != null && reelProvider != null) {
                try {
                  await _downloadMedia(
                    context: context,
                    reelProvider: reelProvider,
                    realPostId: widget.realPostId!,
                  );
                } catch (e) {
                  debugPrint('Error downloading media: $e');
                  if (context.mounted) {
                    AppSnackbar.showError('Failed to download media');
                  }
                }
              } else if (context.mounted) {
                AppSnackbar.showError(ToastMessages.downloadError);
              }
            },
          ),
          if (!_isCurrentUserOwner) ...[
            SizedBox(height: 13.h),
            _OptionItem(
              icon: isNotInterested ? Icons.favorite : Icons.heart_broken,
              label: isNotInterested ? 'Interested' : 'Not interested',
              onTap: () async {
                SocialReelProvider? reelProvider;
                if (widget.realPostId != null) {
                  try {
                    reelProvider = Provider.of<SocialReelProvider>(
                      context,
                      listen: false,
                    );
                  } catch (e) {
                    debugPrint('Error getting provider: $e');
                  }
                }

                Navigator.of(context).pop();

                if (widget.realPostId != null && reelProvider != null) {
                  try {
                    reelProvider.toggleNotInterestedLocal(widget.realPostId!);
                    await reelProvider.markNotInterestedPost(
                      realPostId: widget.realPostId!,
                    );
                  } catch (e) {
                    debugPrint('Error marking post as not interested: $e');
                  }
                }
              },
            ),
          ],
          SizedBox(height: 13.h),
          if (_isCurrentUserOwner) ...[
            _OptionItem(
              icon: Icons.delete_outline,
              label: 'Delete',
              onTap: _handleDeleteTap,
            ),
          ] else
            _OptionItem(
              icon: Icons.flag_outlined,
              label: 'Report',
              onTap: () {
                if (widget.realPostId == null) return;

                Navigator.of(context).pop();
                context.push(
                  AppRoutes.reportIssue,
                  extra: {'realPostId': widget.realPostId},
                );
              },
            ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 15.h),
            height: 1.h,
            color: const Color(0xFF111111),
          ),
          if (_showSpeedControl) ...[
            _SpeedOption(
              selectedSpeed: _selectedSpeed,
              onSpeedChanged: (speed) {
                setState(() {
                  _selectedSpeed = speed;
                  final speedValue = double.parse(speed.replaceAll('x', ''));
                  widget.onSpeedChanged?.call(speedValue);
                });
              },
            ),
            SizedBox(height: 13.h),
          ],
          _OptionItem(
            icon: Icons.cloud_off_outlined,
            label: 'Offline watching',
            onTap: () async {
              SocialReelProvider? reelProvider;
              if (widget.realPostId != null) {
                try {
                  reelProvider = Provider.of<SocialReelProvider>(
                    context,
                    listen: false,
                  );
                } catch (e) {
                  debugPrint('Error getting provider: $e');
                }
              }

              Navigator.of(context).pop();

              if (widget.realPostId == null || reelProvider == null) {
                if (context.mounted) {
                  AppSnackbar.showError(ToastMessages.genericError);
                }
                return;
              }

              await _saveForOffline(context, reelProvider);
            },
          ),
          SizedBox(height: 13.h),
          _OptionItemWithTrailing(
            icon: Icons.text_fields_outlined,
            label: 'Captions and translation',
            trailing: Switch.adaptive(
              value: _captionsEnabled,
              onChanged: (value) {
                setState(() => _captionsEnabled = value);
                Provider.of<SocialReelProvider>(context, listen: false)
                    .setReelCaptionsTranslationEnabled(value);
              },
              activeTrackColor: Colors.white.withValues(alpha: 0.35),
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: const Color(0xFF111111),
            ),
          ),
          SizedBox(height: 13.h),
          _OptionItem(
            icon: Icons.help_outline,
            label: 'Why this post',
            onTap: () async {
              SocialReelProvider? reelProvider;
              if (widget.realPostId != null) {
                try {
                  reelProvider = Provider.of<SocialReelProvider>(
                    context,
                    listen: false,
                  );
                } catch (e) {
                  debugPrint('Error getting provider: $e');
                }
              }

              Navigator.of(context).pop();

              if (widget.realPostId != null && reelProvider != null) {
                final description = await _showWhyPostBottomSheet(context);
                if (description != null && description.isNotEmpty) {
                  try {
                    await reelProvider.createReelWhyPost(
                      realPostId: widget.realPostId!,
                      description: description,
                    );
                  } catch (e) {
                    debugPrint('Error creating reel why post: $e');
                  }
                }
              }
            },
          ),
          SizedBox(height: 13.h),
          _OptionItem(
            icon: Icons.trending_up,
            label: 'Promote',
            onTap: () async {
              SocialReelProvider? reelProvider;
              if (widget.realPostId != null) {
                try {
                  reelProvider = Provider.of<SocialReelProvider>(
                    context,
                    listen: false,
                  );
                } catch (e) {
                  debugPrint('Error getting provider: $e');
                }
              }

              if (widget.realPostId != null && reelProvider != null) {
                final result = await _showPromoteBottomSheet(context);
                if (result != null && context.mounted) {
                  try {
                    final paymentId = await _runPromotePaymentFlow(
                      context,
                      amount: result.amount.toDouble(),
                      reelId: widget.realPostId!,
                      promotionDays: result.days,
                    );
                    if (paymentId != null && context.mounted) {
                      await reelProvider.createPostToPromote(
                        reelId: widget.realPostId!,
                        promotionDays: result.days,
                        promotionAmount: result.amount,
                        referenceNumber:
                            'REF${DateTime.now().millisecondsSinceEpoch}',
                        paymentMethodId: paymentId,
                      );
                    }
                  } catch (e) {
                    debugPrint('Error promoting reel: $e');
                    if (context.mounted) {
                      AppSnackbar.showError(
                        'Failed to promote reel: ${e.toString()}',
                      );
                    }
                  }
                }
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              } else {
                Navigator.of(context).pop();
                AppSnackbar.showError('Unable to promote - reel not found');
              }
            },
          ),
          SizedBox(height: 13.h),
          // _OptionItem(
          //   icon: Icons.shuffle,
          //   label: 'Remix',
          //   onTap: () {
          //     Navigator.of(context).pop();
          //     context.push(AppRoutes.socialRemix);
          //   },
          // ),
          // SizedBox(height: 5.h),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Legacy layout (_buildOldLayout) removed — use _buildFigmaLayout instead.
  // Had: Clear display, View QR Code, Picture-in-Picture, split containers.
  // ---------------------------------------------------------------------------

  // void _showPostQr(BuildContext context, PostModel post) {
  //   Get.bottomSheet(
  //     Container(
  //       padding: const EdgeInsets.all(20),
  //       decoration: const BoxDecoration(
  //         color: Colors.white,
  //         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  //       ),
  //       child: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           const Text(
  //             "Post QR Code",
  //             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  //           ),
  //
  //           const SizedBox(height: 8),
  //
  //           Text(
  //             post.title ?? "Scan to view this post",
  //             textAlign: TextAlign.center,
  //             style: const TextStyle(color: Colors.grey),
  //           ),
  //
  //           const SizedBox(height: 20),
  //
  //           // ✅ QR Code (Post based)
  //           QrImageView(
  //             data: "https://yourapp.com/post/${post.id}",
  //             version: QrVersions.auto,
  //             size: 200,
  //           ),
  //
  //           const SizedBox(height: 20),
  //
  //           const Text(
  //             "Scan to open this post",
  //             style: TextStyle(color: Colors.grey),
  //           ),
  //
  //           const SizedBox(height: 10),
  //         ],
  //       ),
  //     ),
  //     isScrollControlled: true,
  //   );
  // }
  // void _showPostQr(BuildContext context) {
  //   showDialog(
  //     context: context,
  //     builder: (_) {
  //       return Dialog(
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(20),
  //         ),
  //         child: Container(
  //           padding: const EdgeInsets.all(24),
  //           child: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               const Text(
  //                 "QR Code",
  //                 style: TextStyle(
  //                   fontSize: 18,
  //                   fontWeight: FontWeight.bold,
  //                 ),
  //               ),
  //
  //               const SizedBox(height: 20),
  //
  //               // ✅ Big QR Icon
  //               const Icon(
  //                 Icons.qr_code,
  //                 size: 150,
  //                 color: Colors.white,
  //               ),
  //
  //               const SizedBox(height: 20),
  //
  //               const Text(
  //                 "Scan to view",
  //                 style: TextStyle(color: Colors.grey),
  //               ),
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  void _showPostQr(BuildContext context, String? qrCodeBase64) {
    showDialog(
      context: context,
      builder: (_) {
        Uint8List? qrBytes;

        try {
          if (qrCodeBase64 != null && qrCodeBase64.isNotEmpty) {
            // ✅ Remove prefix "data:image/png;base64,"
            final base64Str = qrCodeBase64.split(',').last;
            qrBytes = base64Decode(base64Str);
          }
        } catch (e) {
          debugPrint("QR decode error: $e");
        }

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "QR Code",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                // ✅ DYNAMIC QR IMAGE
                if (qrBytes != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      qrBytes,
                      height: 180,
                      width: 180,
                      fit: BoxFit.contain,
                    ),
                  )
                else
                  const Icon(
                    Icons.qr_code,
                    size: 150,
                    color: Colors.grey,
                  ),

                const SizedBox(height: 20),

                const Text(
                  "Scan to view",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OptionItem extends StatelessWidget {
  const _OptionItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDisabled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: Row(
        children: [
          Icon(
            icon,
            size: 18.w,
            color: isDisabled ? Colors.white.withOpacity(0.4) : Colors.white,
          ),
          SizedBox(width: 10.w),
          Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 16.sp,
              color: isDisabled ? Colors.white.withOpacity(0.4) : Colors.white,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionItemWithTrailing extends StatelessWidget {
  const _OptionItemWithTrailing({
    required this.icon,
    required this.label,
    required this.trailing,
  });

  final IconData icon;
  final String label;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18.w, color: Colors.white),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 16.sp,
              color: Colors.white,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
        ),
        trailing,
      ],
    );
  }
}

class _SpeedOption extends StatelessWidget {
  const _SpeedOption({
    required this.selectedSpeed,
    required this.onSpeedChanged,
  });

  final String selectedSpeed;
  final ValueChanged<String> onSpeedChanged;

  @override
  Widget build(BuildContext context) {
    final speeds = ['0.5x', '1.0x', '1.5x', '2.0x'];

    return Row(
      children: [
        Icon(Icons.speed_outlined, size: 18.w, color: Colors.white),
        SizedBox(width: 10.w),
        Text(
          'Speed',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 16.sp,
            color: Colors.white,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.2,
          ),
        ),
        const Spacer(),
        // Speed selector buttons
        Container(
          height: 30.h,
          padding: EdgeInsets.all(2.h),
          decoration: BoxDecoration(
            color: const Color(0xFF111111),
            borderRadius: BorderRadius.circular(6.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: speeds.map((speed) {
              final isSelected = speed == selectedSpeed;
              return GestureDetector(
                onTap: () => onSpeedChanged(speed),
                child: Container(
                  width: 40.w,
                  height: 26.h,
                  margin: EdgeInsets.only(right: 2.w),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF353536)
                        : const Color(0xFF111111),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Center(
                    child: Text(
                      speed,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 12.sp,
                        color: isSelected
                            ? Colors.white
                            : Colors.white.withOpacity(0.4),
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _WhyPostBottomSheet extends StatelessWidget {
  const _WhyPostBottomSheet({required this.descriptionController});

  final TextEditingController descriptionController;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                margin: EdgeInsets.only(top: 6.5.h),
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF9B9B9B),
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),

              // Content container
              Container(
                margin: EdgeInsets.only(top: 15.h, left: 10.w, right: 10.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF353536),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20.r),
                  ),
                ),
                padding: EdgeInsets.all(20.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      'Why this post?',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 18.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Text field
                    TextField(
                      controller: descriptionController,
                      maxLines: 4,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        color: Colors.white,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Please share your feedback...',
                        hintStyle: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          color: Colors.white.withOpacity(0.5),
                        ),
                        filled: true,
                        fillColor: const Color(0xFF2A2A2A),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: BorderSide(
                            color: Colors.white.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        contentPadding: EdgeInsets.all(12.w),
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Buttons row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            'Cancel',
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 14.sp,
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                        ),
                        SizedBox(width: 16.w),
                        TextButton(
                          onPressed: () {
                            final description = descriptionController.text
                                .trim();
                            Navigator.of(context).pop(description);
                          },
                          child: Text(
                            'Submit',
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 14.sp,
                              color: Colors.blue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
            ],
          ),
        ),
      ),
    );
  }
}

// class _PromoteReelBottomSheet extends StatelessWidget {
//   const _PromoteReelBottomSheet({
//     required this.daysController,
//     required this.amountController,
//   });
//
//   final TextEditingController daysController;
//   final TextEditingController amountController;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: const Color(0xFF111111),
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
//       ),
//       child: SafeArea(
//         top: false,
//         child: Padding(
//           padding: EdgeInsets.only(
//             bottom: MediaQuery.of(context).viewInsets.bottom,
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 margin: EdgeInsets.only(top: 6.5.h),
//                 width: 40.w,
//                 height: 4.h,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF9B9B9B),
//                   borderRadius: BorderRadius.circular(4.r),
//                 ),
//               ),
//               Container(
//                 margin: EdgeInsets.only(top: 15.h, left: 10.w, right: 10.w),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF353536),
//                   borderRadius: BorderRadius.vertical(
//                     top: Radius.circular(20.r),
//                   ),
//                 ),
//                 padding: EdgeInsets.all(20.w),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Promote Reel',
//                       style: AppTypography.bodyMedium.copyWith(
//                         fontSize: 18.sp,
//                         color: Colors.white,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     SizedBox(height: 20.h),
//                     TextField(
//                       controller: daysController,
//                       keyboardType: TextInputType.number,
//                       style: AppTypography.bodyMedium.copyWith(
//                         fontSize: 14.sp,
//                         color: Colors.white,
//                       ),
//                       decoration: InputDecoration(
//                         hintText: 'Promotion days (e.g. 3)',
//                         hintStyle: AppTypography.bodyMedium.copyWith(
//                           fontSize: 14.sp,
//                           color: Colors.white.withOpacity(0.5),
//                         ),
//                         filled: true,
//                         fillColor: const Color(0xFF2A2A2A),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10.r),
//                           borderSide: BorderSide.none,
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10.r),
//                           borderSide: BorderSide.none,
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10.r),
//                           borderSide: BorderSide(
//                             color: Colors.white.withOpacity(0.3),
//                             width: 1,
//                           ),
//                         ),
//                         contentPadding: EdgeInsets.all(12.w),
//                       ),
//                     ),
//                     SizedBox(height: 16.h),
//                     TextField(
//                       controller: amountController,
//                       keyboardType: TextInputType.number,
//                       style: AppTypography.bodyMedium.copyWith(
//                         fontSize: 14.sp,
//                         color: Colors.white,
//                       ),
//                       decoration: InputDecoration(
//                         hintText: 'Promotion amount',
//                         hintStyle: AppTypography.bodyMedium.copyWith(
//                           fontSize: 14.sp,
//                           color: Colors.white.withOpacity(0.5),
//                         ),
//                         filled: true,
//                         fillColor: const Color(0xFF2A2A2A),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10.r),
//                           borderSide: BorderSide.none,
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10.r),
//                           borderSide: BorderSide.none,
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10.r),
//                           borderSide: BorderSide(
//                             color: Colors.white.withOpacity(0.3),
//                             width: 1,
//                           ),
//                         ),
//                         contentPadding: EdgeInsets.all(12.w),
//                       ),
//                     ),
//                     SizedBox(height: 20.h),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.end,
//                       children: [
//                         TextButton(
//                           onPressed: () => Navigator.of(context).pop(),
//                           child: Text(
//                             'Cancel',
//                             style: AppTypography.bodyMedium.copyWith(
//                               fontSize: 14.sp,
//                               color: Colors.white.withOpacity(0.7),
//                             ),
//                           ),
//                         ),
//                         SizedBox(width: 16.w),
//                         TextButton(
//                           onPressed: () {
//                             final days = int.tryParse(daysController.text.trim());
//                             final amount =
//                                 int.tryParse(amountController.text.trim());
//                             if (days != null &&
//                                 days > 0 &&
//                                 amount != null &&
//                                 amount > 0) {
//                               Navigator.of(context).pop((days: days, amount: amount));
//                             } else {
//                               AppSnackbar.showError(
//                                 'Please enter valid promotion days and amount',
//                               );
//                             }
//                           },
//                           child: Text(
//                             'Promote',
//                             style: AppTypography.bodyMedium.copyWith(
//                               fontSize: 14.sp,
//                               color: Colors.green,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//               SizedBox(height: 10.h),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
// }

class _PromoteReelBottomSheet extends StatelessWidget {
  const _PromoteReelBottomSheet({
    required this.daysController,
    required this.amountController,
  });

  final TextEditingController daysController;
  final TextEditingController amountController;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: EdgeInsets.only(top: 6.5.h),
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF9B9B9B),
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              Container(
                margin: EdgeInsets.only(top: 15.h, left: 10.w, right: 10.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF353536),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20.r),
                  ),
                ),
                padding: EdgeInsets.all(20.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// 🔥 TITLE
                    Text(
                      'Promote Reel',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 18.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    SizedBox(height: 10.h),

                    /// ✅ GUIDANCE TEXT (Instagram-like)
                    Text(
                      'Reach more people by promoting this reel.',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 13.sp,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),

                    SizedBox(height: 12.h),

                    /// ✅ STEP GUIDE
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildGuideItem(
                            '1. Select how many days you want to run promotion'),
                        _buildGuideItem(
                            '2. Set your budget amount'),
                        _buildGuideItem(
                            '3. Your reel will reach a wider audience'),
                      ],
                    ),

                    SizedBox(height: 20.h),

                    /// 🔢 DAYS INPUT
                    TextField(
                      controller: daysController,
                      keyboardType: TextInputType.number,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        color: Colors.white,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Promotion days (e.g. 3)',
                        hintStyle: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          color: Colors.white.withOpacity(0.5),
                        ),
                        filled: true,
                        fillColor: const Color(0xFF2A2A2A),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: BorderSide(
                            color: Colors.white.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        contentPadding: EdgeInsets.all(12.w),
                      ),
                    ),

                    SizedBox(height: 16.h),

                    /// 💰 AMOUNT INPUT
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        color: Colors.white,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Promotion amount',
                        hintStyle: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          color: Colors.white.withOpacity(0.5),
                        ),
                        filled: true,
                        fillColor: const Color(0xFF2A2A2A),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: BorderSide(
                            color: Colors.white.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        contentPadding: EdgeInsets.all(12.w),
                      ),
                    ),

                    SizedBox(height: 20.h),

                    /// 🔘 ACTION BUTTONS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            'Cancel',
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 14.sp,
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                        ),
                        SizedBox(width: 16.w),
                        TextButton(
                          onPressed: () {
                            final days =
                            int.tryParse(daysController.text.trim());
                            final amount =
                            int.tryParse(amountController.text.trim());
                            if (days != null &&
                                days > 0 &&
                                amount != null &&
                                amount > 0) {
                              Navigator.of(context)
                                  .pop((days: days, amount: amount));
                            } else {
                              AppSnackbar.showError(
                                'Please enter valid promotion days and amount',
                              );
                            }
                          },
                          child: Text(
                            'Promote',
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 14.sp,
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
            ],
          ),
        ),
      ),
    );
  }

  /// ✅ GUIDE ITEM WIDGET
  Widget _buildGuideItem(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle, size: 14.sp, color: Colors.green),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 12.sp,
                color: Colors.white.withOpacity(0.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}