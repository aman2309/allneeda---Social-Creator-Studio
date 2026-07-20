import '../../domain/entities/profile_setting.dart';
import 'notification_setting_model.dart';

/// Profile setting data model
class ProfileSettingModel extends ProfileSetting {
  const ProfileSettingModel({
    super.id,
    required super.userId,
    required super.smsAlerts,
    required super.appTheme,
    required super.termsCondition,
    required super.privacyPolicy,
    required super.notifications,
  });

  factory ProfileSettingModel.fromJson(Map<String, dynamic> json) {
    final notificationsJson =
        json['Notification'] as List<dynamic>? ??
        json['notifications'] as List<dynamic>? ??
        [];

    // Handle User_id which can be an int or an object with user_id field
    int userId = 0;
    if (json['User_id'] != null) {
      if (json['User_id'] is int) {
        userId = json['User_id'] as int;
      } else if (json['User_id'] is Map<String, dynamic>) {
        final userObj = json['User_id'] as Map<String, dynamic>;
        userId = userObj['user_id'] as int? ?? 0;
      }
    } else if (json['user_id'] != null) {
      userId = json['user_id'] as int? ?? 0;
    }

    return ProfileSettingModel(
      id: json['_id'] as String? ?? json['id'] as String?,
      userId: userId,
      smsAlerts:
          json['SmsAlerts'] as bool? ?? json['smsAlerts'] as bool? ?? false,
      appTheme: json['appTheme'] as String? ?? 'Red & White',
      termsCondition:
          json['TermsCondition'] as bool? ??
          json['termsCondition'] as bool? ??
          false,
      privacyPolicy:
          json['PrivacyPolicy'] as bool? ??
          json['privacyPolicy'] as bool? ??
          false,
      notifications: notificationsJson
          .map(
            (item) =>
                NotificationSettingModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson({bool includeUserId = false}) {
    return {
      if (includeUserId) 'User_id': userId,
      'SmsAlerts': smsAlerts,
      'appTheme': appTheme,
      'TermsCondition': termsCondition,
      'PrivacyPolicy': privacyPolicy,
      'Notification': notifications
          .map(
            (n) => NotificationSettingModel(
              type: n.type,
              status: n.status,
            ).toJson(),
          )
          .toList(),
    };
  }
}
