import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/constants/toast_messages.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/watermark_util.dart';
import 'package:mr_amani_customer_app/core/widgets/download_progress_overlay.dart';
import 'package:mr_amani_customer_app/features/offline_media/data/services/offline_media_storage_service.dart';
import 'package:mr_amani_customer_app/features/offline_media/presentation/providers/offline_media_provider.dart';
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
  static const Color _sectionColor = Color(0xFF111111);
  static const Color _speedChipActiveColor = Color(0xFF353536);
  static const List<String> _speedLabels = ['0.5x', '1.0x', '1.5x', '2.0x'];

  late String _selectedSpeed;
  bool _autoScrollEnabled = false;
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
      _captionsEnabled = Provider.of<SocialReelProvider>(
        context,
        listen: false,
      ).isReelCaptionsTranslationEnabled;
    }
  }

  String _formatSpeedLabel(double speed) {
    if (speed == 0.5) return '0.5x';
    if (speed == 1.0) return '1.0x';
    if (speed == 1.5) return '1.5x';
    if (speed == 2.0) return '2.0x';
    return '${speed}x';
  }

  Future<void> _saveForOffline(
    BuildContext context,
    SocialReelProvider reelProvider,
  ) async {
    try {
      Reel? reel;
      try {
        reel = reelProvider.reels.firstWhere(
          (r) => r.realPostId == widget.realPostId,
        );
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

      var viewCount =
          (reel.totalLike ?? 0) +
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
      final String displayName = reel.senderName ?? '';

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
        final hasStorage = await PermissionHelper.instance
            .requestStorageForDownload(context, featureName: 'downloading');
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

      // Register with offline storage so it also shows up on the app's
      // Downloads screen, reusing the file that was just downloaded above.
      try {
        var viewCount =
            (reel.totalLike ?? 0) +
            (reel.totalShare ?? 0) +
            (reel.totalComment ?? 0);
        if (viewCount == 0) {
          viewCount = reel.totalLike ?? 0;
        }
        final saved = await OfflineMediaStorageService.instance.saveForOffline(
          realPostId: realPostId,
          isVideo: isVideo,
          mediaUrl: mediaUrl,
          thumbnailUrl: reel.coverImage.isNotEmpty
              ? reel.coverImage
              : (reel.image.isNotEmpty ? reel.image.first : ''),
          title: reel.caption ?? reel.title,
          creatorName: reel.senderName ?? '',
          viewCount: viewCount,
          localFilePath: finalFilePath,
        );
        if (saved != null && context.mounted) {
          Provider.of<OfflineMediaProvider>(context, listen: false).refresh();
        }
      } catch (e) {
        debugPrint('Error registering downloaded media offline: $e');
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

  void _handleDownloadTap() async {
    SocialReelProvider? reelProvider;
    if (widget.realPostId != null) {
      try {
        reelProvider = Provider.of<SocialReelProvider>(context, listen: false);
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
  }

  void _handleNotInterestedTap() async {
    SocialReelProvider? reelProvider;
    if (widget.realPostId != null) {
      try {
        reelProvider = Provider.of<SocialReelProvider>(context, listen: false);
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
  }

  void _handleReportTap() {
    if (widget.realPostId == null) return;

    Navigator.of(context).pop();

    String? creatorMongoId;
    try {
      final reelProvider = context.read<SocialReelProvider>();
      final inList = reelProvider.reels
          .where((r) => r.realPostId == widget.realPostId)
          .toList();
      if (inList.isNotEmpty) {
        creatorMongoId = inList.first.creatorMongoId;
      } else if (reelProvider.singleReel?.realPostId == widget.realPostId) {
        creatorMongoId = reelProvider.singleReel?.creatorMongoId;
      }
    } catch (_) {}

    context.push(
      AppRoutes.reportIssue,
      extra: {
        'realPostId': widget.realPostId,
        'creatorMongoId': creatorMongoId,
      },
    );
  }

  void _handleOfflineWatchingTap() async {
    SocialReelProvider? reelProvider;
    if (widget.realPostId != null) {
      try {
        reelProvider = Provider.of<SocialReelProvider>(context, listen: false);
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
  }

  void _handleSpeedChanged(String speed) {
    setState(() {
      _selectedSpeed = speed;
      final speedValue = double.parse(speed.replaceAll('x', ''));
      widget.onSpeedChanged?.call(speedValue);
    });
  }

  void _handleWhyThisPostTap() async {
    SocialReelProvider? reelProvider;
    if (widget.realPostId != null) {
      try {
        reelProvider = Provider.of<SocialReelProvider>(context, listen: false);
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
  }

  @override
  Widget build(BuildContext context) {
    final isNotInterested =
        widget.realPostId != null &&
        Provider.of<SocialReelProvider>(
          context,
        ).isNotInterested(widget.realPostId!);

    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * .85,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDragHandle(),

                SizedBox(height: 16.h),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      /// SECTION 1 — Post actions
                      _buildSectionContainer([
                        _buildOptionRow(
                          leading: _leadingIcon(Icons.download_outlined),
                          label: 'Download',
                          onTap: _handleDownloadTap,
                        ),
                        _buildOptionRow(
                          leading: _leadingIcon(
                            isNotInterested
                                ? Icons.favorite
                                : Icons.heart_broken,
                          ),
                          label: isNotInterested
                              ? 'Interested'
                              : 'Not interested',
                          onTap: _handleNotInterestedTap,
                        ),
                        _buildOptionRow(
                          leading: _leadingIcon(Icons.flag_outlined),
                          label: 'Report',
                          onTap: _handleReportTap,
                        ),
                      ]),

                      SizedBox(height: 12.h),

                      /// SECTION 2 — Playback / viewing settings
                      _buildSectionContainer([
                        _buildSpeedRow(),
                        _buildOptionRow(
                          leading: _leadingIcon(Icons.cloud_off_outlined),
                          label: 'Offline watching',
                          onTap: _handleOfflineWatchingTap,
                        ),
                        _buildOptionRow(
                          leading: _leadingIcon(Icons.arrow_upward),
                          label: 'Auto scroll',
                          trailing: _buildToggle(
                            value: _autoScrollEnabled,
                            onChanged: (value) =>
                                setState(() => _autoScrollEnabled = value),
                          ),
                        ),
                        _buildOptionRow(
                          leading: _leadingText('Aa'),
                          label: 'Captions and translation',
                          trailing: _buildToggle(
                            value: _captionsEnabled,
                            onChanged: (value) {
                              setState(() => _captionsEnabled = value);
                              Provider.of<SocialReelProvider>(
                                context,
                                listen: false,
                              ).setReelCaptionsTranslationEnabled(value);
                            },
                          ),
                        ),
                      ]),

                      SizedBox(height: 12.h),

                      /// SECTION 3 — Post information
                      _buildSectionContainer([
                        _buildOptionRow(
                          leading: _leadingIcon(Icons.help_outline),
                          label: 'Why this post ?',
                          onTap: _handleWhyThisPostTap,
                        ),
                      ]),
                    ],
                  ),
                ),

                SizedBox(height: 12.h),
              ],
            ),
          ),
        ),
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

  Widget _buildSectionContainer(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: _sectionColor,
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }

  Widget _buildOptionRow({
    required Widget leading,
    required String label,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 13.h),
        child: Row(
          children: [
            SizedBox(
              width: 24.w,
              height: 24.w,
              child: Center(child: leading),
            ),

            SizedBox(width: 14.w),

            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.2,
                ),
              ),
            ),

            if (trailing != null) ...[SizedBox(width: 12.w), trailing],
          ],
        ),
      ),
    );
  }

  Widget _leadingIcon(IconData icon) =>
      Icon(icon, size: 22.w, color: Colors.white);

  Widget _leadingText(String text) => Text(
    text,
    style: AppTypography.bodyMedium.copyWith(
      fontSize: 17.sp,
      color: Colors.white,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
    ),
  );

  Widget _buildToggle({
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return CupertinoSwitch(
      value: value,
      onChanged: onChanged,
      activeTrackColor: const Color(0xFF34C759),
      inactiveTrackColor: const Color(0xFF3A3A3C),
      thumbColor: Colors.white,
    );
  }

  Widget _buildSpeedRow() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 13.h),
      child: Row(
        children: [
          SizedBox(
            width: 24.w,
            height: 24.w,
            child: Center(child: _leadingIcon(Icons.speed_outlined)),
          ),

          SizedBox(width: 14.w),

          Expanded(
            child: Text(
              'Speed',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 16.sp,
                color: Colors.white,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.2,
              ),
            ),
          ),

          SizedBox(width: 10.w),

          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: _buildSpeedSelector(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpeedSelector() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < _speedLabels.length; i++) ...[
            if (i > 0) SizedBox(width: 3.w),
            GestureDetector(
              onTap: () => _handleSpeedChanged(_speedLabels[i]),
              child: Container(
                width: 52.w,
                height: 34.h,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _speedLabels[i] == _selectedSpeed
                      ? _speedChipActiveColor
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  _speedLabels[i],
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 14.sp,
                    color: _speedLabels[i] == _selectedSpeed
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.4),
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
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
                          color: Colors.white.withValues(alpha: 0.5),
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
                            color: Colors.white.withValues(alpha: 0.3),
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
                              color: Colors.white.withValues(alpha: 0.7),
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
