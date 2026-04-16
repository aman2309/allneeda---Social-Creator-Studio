/// Notification setting entity
class NotificationSetting {
  const NotificationSetting({
    required this.type,
    required this.status,
  });

  final String type;
  final bool status;

  NotificationSetting copyWith({
    String? type,
    bool? status,
  }) {
    return NotificationSetting(
      type: type ?? this.type,
      status: status ?? this.status,
    );
  }
}

