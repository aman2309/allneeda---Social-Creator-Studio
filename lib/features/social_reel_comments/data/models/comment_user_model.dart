import '../../domain/entities/comment_user.dart';

/// Comment user data model
class CommentUserModel extends CommentUser {
  const CommentUserModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    super.phoneNo,
    super.userId,
    super.email,
    super.bio,
    super.userImage,
  });

  factory CommentUserModel.fromJson(Map<String, dynamic> json) {
    return CommentUserModel(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      phoneNo: json['phoneNo'] as String?,
      userId: json['user_id'] as int? ?? json['userId'] as int?,
      email: json['Email'] as String? ?? json['email'] as String?,
      bio: json['Bio'] as String? ?? json['bio'] as String?,
      userImage: json['user_image'] as String? ?? json['userImage'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      if (phoneNo != null) 'phoneNo': phoneNo,
      if (userId != null) 'user_id': userId,
      if (email != null) 'Email': email,
      if (bio != null) 'Bio': bio,
      if (userImage != null) 'user_image': userImage,
    };
  }
}
