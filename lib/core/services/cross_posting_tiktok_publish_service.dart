import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/entities/uploaded_file.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/usecases/upload_file.dart';

/// Publishes video to TikTok via `POST /api/v2/crossPosting/postToTiktok` (bundle.social).
class CrossPostingTiktokPublishService {
  CrossPostingTiktokPublishService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 30),
                receiveTimeout: const Duration(seconds: 120),
                sendTimeout: const Duration(seconds: 120),
                headers: {'Content-Type': 'application/json'},
              ),
            );

  final Dio _dio;

  static const String _tag = 'TIKTOK_PUBLISH';
  static const int _maxCaptionLength = 2000;

  static void _log(String message) => debugPrint('$_tag $message');

  /// Returns `true` when publish succeeded; `false` on failure or skip.
  Future<bool> postToTiktok({
    required String title,
    required String caption,
    required String videoLocalOrRemotePath,
    Map<String, dynamic>? tiktokOptions,
    String bundleSocialStatus = 'SCHEDULED',
  }) async {
    final remoteVideo = await _resolveRemoteVideoPath(videoLocalOrRemotePath);
    if (remoteVideo == null || remoteVideo.isEmpty) {
      _log('skipped — no public video URL for TikTok');
      return false;
    }

    final resolvedTitle =
        title.trim().isEmpty ? 'Allneeda Video' : title.trim();
    final resolvedCaption = _truncate(
      caption.trim().isEmpty ? resolvedTitle : caption.trim(),
      _maxCaptionLength,
    );

    final payload = <String, dynamic>{
      'title': resolvedTitle,
      'caption': resolvedCaption,
      'videoUrl': remoteVideo,
      'bundleSocialStatus': bundleSocialStatus,
      'tiktokOptions': tiktokOptions ?? ApiEndpoints.defaultTiktokOptions(),
    };

    try {
      _log('POST ${ApiEndpoints.crossPostingV2PostToTiktok}');
      _log('videoUrl host=${Uri.tryParse(remoteVideo)?.host}');

      final response = await _dio.post(
        ApiEndpoints.crossPostingV2PostToTiktok,
        data: payload,
      );

      _log('status=${response.statusCode} body=${response.data}');
      if (response.statusCode != 200 && response.statusCode != 201) {
        return false;
      }
      if (ApiEndpoints.isApiSuccessResponse(response.data)) {
        return true;
      }
      if (response.data is Map) {
        final data = response.data['data'];
        if (data is Map && data['error'] != null) {
          _log(
            'bundle.social error=${data['error']} '
            'desc=${data['error_description'] ?? data['message']}',
          );
        }
      }
      return false;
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

  static String _truncate(String value, int maxLength) {
    if (value.length <= maxLength) return value;
    return value.substring(0, maxLength);
  }

  Future<String?> _resolveRemoteVideoPath(String path) async {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      _log('video already remote');
      return path;
    }

    _log('uploading video for TikTok…');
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
