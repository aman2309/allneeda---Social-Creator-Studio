import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/watermark_util.dart';
import 'package:mr_amani_customer_app/core/widgets/download_progress_overlay.dart';
import 'package:mr_amani_customer_app/core/constants/toast_messages.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class MediaDownloadService {
  static Future<void> download({
    required BuildContext context,
    required SocialReelProvider reelProvider,
    required int realPostId,
  }) async {
    try {
      Reel? reel;

      try {
        reel = reelProvider.reels.firstWhere((r) => r.realPostId == realPostId);
      } catch (_) {
        AppSnackbar.showError('Reel not found');
        return;
      }

      final bool isVideo = reel.videoUrl.isNotEmpty;

      final String? mediaUrl = isVideo
          ? reel.videoUrl.first
          : (reel.image.isNotEmpty
          ? reel.image.first
          : reel.coverImage);

      if (mediaUrl == null || mediaUrl.isEmpty) {
        AppSnackbar.showError('No media available');
        return;
      }

      /// Permission
      final status = await Permission.photos.request();
      if (!status.isGranted && !status.isLimited) {
        AppSnackbar.showError("Storage permission required");
        return;
      }

      final cancelToken = CancelToken();
      DownloadProgressOverlay.show(context, cancelToken: cancelToken);

      final dir = await getApplicationDocumentsDirectory();
      final filePath =
          "${dir.path}/reel_${DateTime.now().millisecondsSinceEpoch}.mp4";

      final dio = Dio();

      await dio.download(
        mediaUrl,
        filePath,
        cancelToken: cancelToken,
        onReceiveProgress: (rec, total) {
          if (total != -1) {
            DownloadProgressOverlay.updateProgress(
                (rec / total * 100).toInt());
          }
        },
      );

      DownloadProgressOverlay.updateProgress(100);

      final file = File(filePath);

      final watermarkedFile = await WatermarkUtil.applyWatermark(
        file,
        isVideo,
        userName: reel.senderName ?? '',
        displayName: reel.senderName ?? '',
      );

      final finalFile = watermarkedFile ?? file;

      DownloadProgressOverlay.dismiss();

      AppSnackbar.showSuccess(
        isVideo
            ? "Video saved successfully"
            : "Image saved successfully",
        context: context,
      );

    } catch (e) {
      DownloadProgressOverlay.dismiss();
      AppSnackbar.showError(ToastMessages.downloadError);
    }
  }
}