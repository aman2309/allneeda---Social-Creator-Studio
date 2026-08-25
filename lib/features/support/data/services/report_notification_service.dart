import 'package:dio/dio.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/network/dio_client.dart';

/// Fire-and-forget service for dispatching system notifications
/// after a report is successfully created.
class ReportNotificationService {
  const ReportNotificationService(this._dio);
  final DioClient _dio;

  /// Sends a "report result updated" notification to the reported user.
  ///
  /// Failures are logged and swallowed — the report is already created.
  Future<void> dispatchReportNotification({
    required int recipientUserId,
    required String reportedUserName,
    required int reelReportsId,
    String? reviewStatus,
  }) async {
    try {
      final message =
          'You anonymously reported "\u201C$reportedUserName\u201D\'s '
          'video for violating our community guidelines.';

      await _dio.post(
        ApiEndpoints.chatNotificationDispatch,
        options: Options(
          headers: {'x-internal-key': AppConstants.chatInternalServiceKey},
        ),
        data: {
          'recipient_user_id': recipientUserId,
          'category': 'report',
          'title': 'Report result updated',
          'message': message,
          'actionLabel': 'Check your report result',
          'actionRoute': '/my-reports/$reelReportsId',
          'meta': {
            'Reel_Reports_id': reelReportsId,
            'reviewStatus': reviewStatus ?? 'pending',
          },
        },
      );
    } catch (e) {
      // Report already succeeded — log and swallow notification failure.
      // ignore: avoid_print
      print('[ReportNotification] dispatch failed: $e');
    }
  }
}
