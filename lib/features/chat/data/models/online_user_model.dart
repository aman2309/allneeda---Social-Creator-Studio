import '../../domain/entities/online_user.dart';

/// Online user data model
class OnlineUserModel extends OnlineUser {
  const OnlineUserModel({
    required super.userId,
    super.firstName,
    super.lastName,
    super.businessName,
  });

  factory OnlineUserModel.fromJson(Map<String, dynamic> json) {
    return OnlineUserModel(
      userId: json['user_id'] as int? ?? json['userId'] as int? ?? 0,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      businessName:
          json['BusinessName'] as String? ?? json['businessName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'firstName': firstName,
      'lastName': lastName,
      'BusinessName': businessName,
    };
  }
}
