import 'notification_setting.dart';

/// Profile setting entity
class ProfileSetting {
  const ProfileSetting({
    required this.userId,
    required this.smsAlerts,
    required this.appTheme,
    required this.termsCondition,
    required this.privacyPolicy,
    required this.notifications,
    this.id,
  });

  final String? id;
  final int userId;
  final bool smsAlerts;
  final String appTheme;
  final bool termsCondition;
  final bool privacyPolicy;
  final List<NotificationSetting> notifications;

  ProfileSetting copyWith({
    String? id,
    int? userId,
    bool? smsAlerts,
    String? appTheme,
    bool? termsCondition,
    bool? privacyPolicy,
    List<NotificationSetting>? notifications,
  }) {
    return ProfileSetting(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      smsAlerts: smsAlerts ?? this.smsAlerts,
      appTheme: appTheme ?? this.appTheme,
      termsCondition: termsCondition ?? this.termsCondition,
      privacyPolicy: privacyPolicy ?? this.privacyPolicy,
      notifications: notifications ?? this.notifications,
    );
  }
}

