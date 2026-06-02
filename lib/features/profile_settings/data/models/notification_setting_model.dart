import '../../domain/entities/notification_setting.dart';

/// Notification setting data model
class NotificationSettingModel extends NotificationSetting {
  const NotificationSettingModel({
    required super.type,
    required super.status,
  });

  factory NotificationSettingModel.fromJson(Map<String, dynamic> json) {
    return NotificationSettingModel(
      type: json['Type'] as String? ?? json['type'] as String,
      status: json['Status'] as bool? ?? json['status'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Type': type,
      'Status': status,
    };
  }
}

