import '../../domain/entities/moderator.dart';

class ModeratorModel extends Moderator {
  ModeratorModel({
    required super.id,
    required super.userId,
    required super.firstName,
    required super.lastName,
    super.email,
    super.userImage,
    required super.moderatorStatus,
  });

  factory ModeratorModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map<String, dynamic> ? json['user'] : null;

    String firstName =
        json["firstName"] ??
        json["first_name"] ??
        user?["firstName"] ??
        user?["first_name"] ??
        "";
    String lastName =
        json["lastName"] ??
        json["last_name"] ??
        user?["lastName"] ??
        user?["last_name"] ??
        "";

    if (firstName.isEmpty && lastName.isEmpty) {
      final name =
          json["fullName"] ??
          json["name"] ??
          user?["fullName"] ??
          user?["name"] ??
          "";
      if (name.isNotEmpty) {
        final parts = name.split(" ");
        firstName = parts[0];
        if (parts.length > 1) {
          lastName = parts.sublist(1).join(" ");
        }
      }
    }

    return ModeratorModel(
      id: json["_id"] ?? user?["_id"] ?? "",
      userId: json["userId"] ?? user?["_id"] ?? json["_id"] ?? "",
      firstName: firstName,
      lastName: lastName,
      email: json["Email"] ?? json["email"] ?? user?["Email"] ?? user?["email"],
      userImage:
          json["user_image"] ??
          json["userImage"] ??
          user?["user_image"] ??
          user?["userImage"],
      moderatorStatus:
          json["status"] ?? json["moderatorStatus"] ?? "not_invited",
    );
  }
}

class GetModeratorModel {
  final String id;
  final String userId;
  final String status;
  final DateTime? invitedAt;
  final DateTime? acceptedAt;
  final DateTime? declinedAt;
  final ModeratorPermissionsModel permissions;
  final ModeratorUserModel? user;

  const GetModeratorModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.permissions,
    this.invitedAt,
    this.acceptedAt,
    this.declinedAt,
    this.user,
  });

  factory GetModeratorModel.fromJson(Map<String, dynamic> json) {
    return GetModeratorModel(
      id: json['_id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      status: json['status'] as String? ?? '',
      invitedAt: DateTime.tryParse(json['invitedAt'] as String? ?? ''),
      acceptedAt: DateTime.tryParse(json['acceptedAt'] as String? ?? ''),
      declinedAt: DateTime.tryParse(json['declinedAt'] as String? ?? ''),
      permissions: ModeratorPermissionsModel.fromJson(
        json['permissions'] as Map<String, dynamic>? ?? {},
      ),
      user: json['user'] is Map<String, dynamic>
          ? ModeratorUserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'status': status,
      'invitedAt': invitedAt?.toIso8601String(),
      'acceptedAt': acceptedAt?.toIso8601String(),
      'declinedAt': declinedAt?.toIso8601String(),
      'permissions': permissions.toJson(),
      'user': user?.toJson(),
    };
  }

  bool get isAccepted => status.toLowerCase() == 'accepted';

  bool get isPending => status.toLowerCase() == 'pending';

  bool get isDeclined => status.toLowerCase() == 'declined';
}

class ModeratorPermissionsModel {
  final bool canRemoveViewers;
  final bool canAddModerator;
  final bool canInviteGuests;
  final bool canAcceptGuestRequests;
  final bool canAddEffects;
  final bool canShareLive;

  const ModeratorPermissionsModel({
    required this.canRemoveViewers,
    required this.canAddModerator,
    required this.canInviteGuests,
    required this.canAcceptGuestRequests,
    required this.canAddEffects,
    required this.canShareLive,
  });

  factory ModeratorPermissionsModel.fromJson(Map<String, dynamic> json) {
    return ModeratorPermissionsModel(
      canRemoveViewers: json['canRemoveViewers'] as bool? ?? false,
      canAddModerator: json['canAddModerator'] as bool? ?? false,
      canInviteGuests: json['canInviteGuests'] as bool? ?? false,
      canAcceptGuestRequests: json['canAcceptGuestRequests'] as bool? ?? false,
      canAddEffects: json['canAddEffects'] as bool? ?? false,
      canShareLive: json['canShareLive'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'canRemoveViewers': canRemoveViewers,
      'canAddModerator': canAddModerator,
      'canInviteGuests': canInviteGuests,
      'canAcceptGuestRequests': canAcceptGuestRequests,
      'canAddEffects': canAddEffects,
      'canShareLive': canShareLive,
    };
  }
}

class ModeratorUserModel {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String userImage;
  final int? userId;

  const ModeratorUserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.userImage,
    this.userId,
  });

  factory ModeratorUserModel.fromJson(Map<String, dynamic> json) {
    return ModeratorUserModel(
      id: json['_id'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      email: json['Email'] as String? ?? '',
      userImage: json['user_image'] as String? ?? '',
      userId: _parseInt(json['user_id']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      'Email': email,
      'user_image': userImage,
      'user_id': userId,
    };
  }

  String get fullName {
    return '$firstName $lastName'.trim();
  }

  static int? _parseInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '');
  }
}
