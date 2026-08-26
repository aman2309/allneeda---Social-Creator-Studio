import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/watermark_util.dart';
import 'package:mr_amani_customer_app/core/widgets/download_progress_overlay.dart';
import 'package:mr_amani_customer_app/core/constants/toast_messages.dart';
import 'package:mr_amani_customer_app/features/offline_media/data/services/offline_media_storage_service.dart';
import 'package:mr_amani_customer_app/features/offline_media/presentation/providers/offline_media_provider.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:mr_amani_customer_app/core/services/permission_helper.dart';

class MediaDownloadService {
  static Future<void> download({
    required BuildContext context,
    required SocialReelProvider reelProvider,
    required int realPostId,
  }) async {
    try {
      final reel = _findReel(reelProvider, realPostId);
      if (reel == null) {
        AppSnackbar.showError('Reel not found');
        return;
      }

      final bool isVideo = reel.videoUrl.isNotEmpty;

      final String mediaUrl = isVideo
          ? reel.videoUrl.first
          : (reel.image.isNotEmpty ? reel.image.first : reel.coverImage);

      if (mediaUrl.isEmpty) {
        AppSnackbar.showError('No media available');
        return;
      }

      final hasStorage = await PermissionHelper.instance
          .requestStorageForDownload(context, featureName: 'downloading');
      if (!hasStorage) return;
      if (!context.mounted) return;

      final cancelToken = CancelToken();
      DownloadProgressOverlay.show(context, cancelToken: cancelToken);

      final extension = _extensionForUrl(mediaUrl, isVideo);
      final fileName =
          "reel_${realPostId}_${DateTime.now().millisecondsSinceEpoch}$extension";
      final downloadDir = await _resolveDownloadDirectory(isVideo);
      if (downloadDir == null) {
        DownloadProgressOverlay.dismiss();
        AppSnackbar.showError(ToastMessages.downloadDirectoryError);
        return;
      }
      final filePath = "${downloadDir.path}/$fileName";

      final dio = Dio();

      if (mediaUrl.startsWith('http')) {
        await dio.download(
          mediaUrl,
          filePath,
          cancelToken: cancelToken,
          onReceiveProgress: (rec, total) {
            if (total != -1) {
              DownloadProgressOverlay.updateProgress(
                (rec / total * 100).toInt(),
              );
            }
          },
        );
      } else {
        await File(mediaUrl).copy(filePath);
        DownloadProgressOverlay.updateProgress(100);
      }

      DownloadProgressOverlay.updateProgress(100);

      final file = File(filePath);
      if (!await file.exists() || await file.length() == 0) {
        DownloadProgressOverlay.dismiss();
        AppSnackbar.showError('Download failed');
        return;
      }

      final watermarkedFile = await WatermarkUtil.applyWatermark(
        file,
        isVideo,
        userName: reel.senderName ?? '',
        displayName: reel.senderName ?? '',
      );

      final finalFile = watermarkedFile ?? file;

      if (watermarkedFile != null && watermarkedFile.path != file.path) {
        await _deleteIfExists(file);
      }

      if (Platform.isAndroid) {
        await _notifyMediaScanner(finalFile.path);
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
          localFilePath: finalFile.path,
        );
        if (saved != null && context.mounted) {
          Provider.of<OfflineMediaProvider>(context, listen: false).refresh();
        }
      } catch (e) {
        debugPrint('MediaDownloadService: Error registering offline media: $e');
      }

      DownloadProgressOverlay.dismiss();

      AppSnackbar.showSuccess(
        isVideo
            ? "Video saved to gallery successfully"
            : "Image saved to gallery successfully",
      );
    } on DioException catch (e) {
      debugPrint('MediaDownloadService.download: DioException: $e');
      DownloadProgressOverlay.dismiss();
      if (e.type != DioExceptionType.cancel) {
        AppSnackbar.showError(ToastMessages.downloadError);
      }
    } catch (e) {
      debugPrint('MediaDownloadService.download: Error: $e');
      DownloadProgressOverlay.dismiss();
      AppSnackbar.showError(ToastMessages.downloadError);
    }
  }

  static Future<Directory?> _resolveDownloadDirectory(bool isVideo) async {
    if (Platform.isAndroid) {
      try {
        const dcimPath = '/storage/emulated/0/DCIM';
        final dcimDir = Directory(dcimPath);

        if (await dcimDir.exists()) {
          final appFolder = isVideo ? 'MrAmani_Videos' : 'MrAmani_Photos';
          final dir = Directory('$dcimPath/$appFolder');
          if (!await dir.exists()) await dir.create(recursive: true);
          return dir;
        }

        final fallbackPath = isVideo
            ? '/storage/emulated/0/Movies/MrAmani'
            : '/storage/emulated/0/Pictures/MrAmani';
        final fallbackDir = Directory(fallbackPath);
        final parentDir = fallbackDir.parent;
        if (await parentDir.exists()) {
          if (!await fallbackDir.exists()) {
            await fallbackDir.create(recursive: true);
          }
          return fallbackDir;
        }
      } catch (e) {
        debugPrint(
          'MediaDownloadService: Error accessing gallery directories: $e',
        );
      }

      return null;
    }

    final dir = Directory('${Directory.systemTemp.path}/mr_amani_downloads');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Reel? _findReel(SocialReelProvider reelProvider, int realPostId) {
    for (final reel in reelProvider.reels) {
      if (reel.realPostId == realPostId) return reel;
    }
    for (final reel in reelProvider.exploreReels) {
      if (reel.realPostId == realPostId) return reel;
    }

    final singleReel = reelProvider.singleReel;
    if (singleReel?.realPostId == realPostId) return singleReel;

    return null;
  }

  static String _extensionForUrl(String mediaUrl, bool isVideo) {
    final parsedPath =
        Uri.tryParse(mediaUrl)?.path.toLowerCase() ?? mediaUrl.toLowerCase();

    if (isVideo) {
      return '.mp4';
    }

    if (parsedPath.endsWith('.png')) return '.png';
    if (parsedPath.endsWith('.jpeg')) return '.jpeg';
    return '.jpg';
  }

  static Future<void> _notifyMediaScanner(String filePath) async {
    try {
      await Process.run('am', [
        'broadcast',
        '-a',
        'android.intent.action.MEDIA_SCANNER_SCAN_FILE',
        '-d',
        'file://$filePath',
      ]);

      await Process.run('am', [
        'broadcast',
        '-a',
        'android.intent.action.MEDIA_SCANNER_SCAN_FILE',
        '-d',
        'file://$filePath',
        '--user',
        '0',
      ]);
    } catch (e) {
      debugPrint('MediaDownloadService: Could not refresh media scanner: $e');
    }
  }

  static Future<void> _deleteIfExists(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
}
