import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/constants/toast_messages.dart';
import 'package:mr_amani_customer_app/core/services/permission_helper.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/download_progress_overlay.dart';
import 'package:mr_amani_customer_app/features/offline_media/data/services/offline_media_storage_service.dart';
import 'package:mr_amani_customer_app/features/offline_media/presentation/providers/offline_media_provider.dart';

/// Saves a completed live recording (remote URL or local file) to the device gallery.
class LiveRecordingDownloadService {
  LiveRecordingDownloadService._();

  static Future<void> download({
    required BuildContext context,
    String? remoteUrl,
    String? localPath,
    String? liveId,
    String? title,
    int? viewCount,
    int? durationSeconds,
  }) async {
    final source = _resolveSource(remoteUrl: remoteUrl, localPath: localPath);
    if (source == null) {
      AppSnackbar.showError(
        'Live recording is not available yet. Please try again in a moment.',
      );
      return;
    }

    final hasStorage = await PermissionHelper.instance
        .requestStorageForDownload(
          context,
          featureName: 'downloading your live',
        );
    if (!hasStorage) return;
    if (!context.mounted) return;

    final cancelToken = CancelToken();
    DownloadProgressOverlay.show(context, cancelToken: cancelToken);

    try {
      const extension = '.mp4';
      final fileName =
          'live_${DateTime.now().millisecondsSinceEpoch}$extension';
      final downloadDir = await _resolveDownloadDirectory();
      if (downloadDir == null) {
        DownloadProgressOverlay.dismiss();
        AppSnackbar.showError(ToastMessages.downloadDirectoryError);
        return;
      }
      final filePath = '${downloadDir.path}/$fileName';

      if (source.startsWith('http')) {
        final dio = Dio();
        await dio.download(
          source,
          filePath,
          cancelToken: cancelToken,
          onReceiveProgress: (received, total) {
            if (total != -1) {
              DownloadProgressOverlay.updateProgress(
                (received / total * 100).toInt(),
              );
            }
          },
        );
      } else {
        await File(source).copy(filePath);
        DownloadProgressOverlay.updateProgress(100);
      }

      final file = File(filePath);
      if (!await file.exists() || await file.length() == 0) {
        DownloadProgressOverlay.dismiss();
        AppSnackbar.showError('Download failed');
        return;
      }

      if (Platform.isAndroid) {
        await _notifyMediaScanner(filePath);
      }

      // Register with offline storage so it also shows up on the app's
      // Downloads screen, reusing the file that was just downloaded above.
      try {
        // Live recordings don't have a numeric post id, so derive a stable
        // negative synthetic id from the liveId to avoid colliding with
        // real (always positive) post ids in the shared downloads store.
        final syntheticId = liveId != null && liveId.isNotEmpty
            ? -(liveId.hashCode.abs()) - 1
            : -DateTime.now().millisecondsSinceEpoch;
        final saved = await OfflineMediaStorageService.instance.saveForOffline(
          realPostId: syntheticId,
          isVideo: true,
          mediaUrl: source,
          thumbnailUrl: '',
          title: title?.isNotEmpty == true ? title! : 'Live recording',
          creatorName: 'You',
          viewCount: viewCount ?? 0,
          durationSeconds: durationSeconds,
          localFilePath: filePath,
        );
        if (saved != null && context.mounted) {
          Provider.of<OfflineMediaProvider>(context, listen: false).refresh();
        }
      } catch (e) {
        debugPrint(
          'LiveRecordingDownloadService: Error registering offline media: $e',
        );
      }

      DownloadProgressOverlay.dismiss();
      AppSnackbar.showSuccess('Video saved to gallery successfully');
    } on DioException catch (e) {
      DownloadProgressOverlay.dismiss();
      if (e.type != DioExceptionType.cancel) {
        AppSnackbar.showError(ToastMessages.downloadError);
      }
    } catch (e) {
      debugPrint('LiveRecordingDownloadService: $e');
      DownloadProgressOverlay.dismiss();
      AppSnackbar.showError(ToastMessages.downloadError);
    }
  }

  static String? _resolveSource({String? remoteUrl, String? localPath}) {
    if (localPath != null && localPath.isNotEmpty) {
      final file = File(localPath);
      if (file.existsSync()) return localPath;
    }
    if (remoteUrl != null && remoteUrl.isNotEmpty) return remoteUrl;
    return null;
  }

  static Future<Directory?> _resolveDownloadDirectory() async {
    if (Platform.isAndroid) {
      try {
        const dcimPath = '/storage/emulated/0/DCIM';
        final dcimDir = Directory(dcimPath);
        if (await dcimDir.exists()) {
          const appFolder = 'MrAmani_Videos';
          final dir = Directory('$dcimPath/$appFolder');
          if (!await dir.exists()) await dir.create(recursive: true);
          return dir;
        }
        final fallbackPath = '/storage/emulated/0/Movies/MrAmani';
        final fallbackDir = Directory(fallbackPath);
        if (await fallbackDir.parent.exists()) {
          if (!await fallbackDir.exists()) {
            await fallbackDir.create(recursive: true);
          }
          return fallbackDir;
        }
      } catch (e) {
        debugPrint('LiveRecordingDownloadService: gallery dir error: $e');
      }
      return null;
    }

    final dir = Directory('${Directory.systemTemp.path}/mr_amani_downloads');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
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
      debugPrint('LiveRecordingDownloadService: media scanner: $e');
    }
  }
}
