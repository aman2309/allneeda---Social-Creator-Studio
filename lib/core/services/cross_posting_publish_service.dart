import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/entities/uploaded_file.dart';
import 'package:mr_amani_customer_app/core/services/cross_posting_tiktok_publish_service.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/usecases/upload_file.dart';

/// Publishes a post to external platforms via cross-posting API (no [BuildContext]).
class CrossPostingPublishService {
  CrossPostingPublishService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 30),
              receiveTimeout: const Duration(seconds: 120),
              sendTimeout: const Duration(seconds: 120),
              headers: {'Content-Type': 'application/json'},
            ),
          );

  final Dio _dio;

  static const String _tag = 'CROSS_POST_PUBLISH';

  static void _log(String message) => debugPrint('$_tag $message');

  static bool _requiresVideo(String platform) {
    final p = platform.toLowerCase();
    return p == 'youtube' || p == 'tiktok';
  }

  static bool _isTiktok(String platform) => platform.toLowerCase() == 'tiktok';

  /// Returns `true` when publish succeeded or was skipped safely; `false` on failure.
  Future<bool> publish({
    required String mongoUserId,
    required List<Map<String, String>> targets,
    required String caption,
    required String title,
    String? videoLocalOrRemotePath,
  }) async {
    if (mongoUserId.isEmpty) {
      _log('skipped — mongo user id missing');
      return false;
    }

    if (targets.isEmpty) {
      _log('skipped — no targets');
      return false;
    }

    try {
      final resolvedTitle = title.trim().isEmpty
          ? 'Allneeda Video'
          : title.trim();
      final publishContent = caption.trim().isEmpty
          ? resolvedTitle
          : caption.trim();

      var workingTargets = List<Map<String, String>>.from(
        targets.map((e) => Map<String, String>.from(e)),
      );

      String? remoteVideoPath;
      if (videoLocalOrRemotePath != null &&
          videoLocalOrRemotePath.trim().isNotEmpty) {
        remoteVideoPath = await _resolveRemoteVideoPath(
          videoLocalOrRemotePath.trim(),
        );
      }

      final needsVideo = workingTargets.any(
        (t) => _requiresVideo(t['platform'] ?? ''),
      );

      if (needsVideo && (remoteVideoPath == null || remoteVideoPath.isEmpty)) {
        _log(
          'no public video URL — removing youtube/tiktok from publish targets',
        );
        workingTargets = workingTargets
            .where((t) => !_requiresVideo(t['platform'] ?? ''))
            .toList();
      }

      if (workingTargets.isEmpty) {
        _log('skipped — no targets left after video filter');
        return false;
      }

      final tiktokSelected = workingTargets.any(
        (t) => _isTiktok(t['platform'] ?? ''),
      );
      final otherTargets = workingTargets
          .where((t) => !_isTiktok(t['platform'] ?? ''))
          .toList();

      var tiktokOk = true;
      if (tiktokSelected) {
        if (remoteVideoPath == null || remoteVideoPath.isEmpty) {
          _log('TikTok skipped — video URL required');
          tiktokOk = false;
        } else {
          tiktokOk = await CrossPostingTiktokPublishService(dio: _dio)
              .postToTiktok(
                title: resolvedTitle,
                caption: publishContent,
                videoLocalOrRemotePath: remoteVideoPath,
              );
        }
      }

      if (otherTargets.isEmpty) {
        return tiktokOk;
      }

      Map<String, dynamic>? media;
      if (remoteVideoPath != null && remoteVideoPath.isNotEmpty) {
        media = <String, dynamic>{
          'mediaUrl': remoteVideoPath,
          'videoPath': remoteVideoPath,
          'title': resolvedTitle,
          'description': publishContent,
          'privacyStatus': 'public',
        };
      }

      final payload = <String, dynamic>{
        'userId': mongoUserId,
        'internalPostId': 'post_${DateTime.now().millisecondsSinceEpoch}',
        'content': publishContent,
        'targets': otherTargets,
        if (media != null) 'media': media,
      };

      _log('POST ${ApiEndpoints.crossPostingPublish}');
      _log('targets=$otherTargets hasMedia=${media != null}');

      final response = await _dio.post(
        ApiEndpoints.crossPostingPublish,
        data: payload,
      );

      _log('status=${response.statusCode} body=${response.data}');
      final otherOk = response.statusCode == 200 || response.statusCode == 201;
      return tiktokOk && otherOk;
    } on DioException catch (e, stack) {
      _log(
        'DioException type=${e.type} status=${e.response?.statusCode} '
        'message=${e.message}',
      );
      debugPrintStack(stackTrace: stack);
      return false;
    } catch (e, stack) {
      _log('error=$e');
      debugPrintStack(stackTrace: stack);
      return false;
    }
  }

  Future<String?> _resolveRemoteVideoPath(String path) async {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      _log('video already remote');
      return path;
    }

    _log('uploading video for cross-post…');
    final uploadFileUseCase = sl<UploadFile>();
    final result = await uploadFileUseCase(path);

    return result.fold(
      (failure) {
        _log('video upload failed: ${failure.message}');
        return null;
      },
      (UploadedFile uploaded) {
        if (uploaded.url.isNotEmpty) return uploaded.url;
        if (uploaded.location.isNotEmpty) return uploaded.location;
        if (uploaded.serverFile.isNotEmpty) return uploaded.serverFile;
        _log('video upload missing remote path');
        return null;
      },
    );
  }
}
