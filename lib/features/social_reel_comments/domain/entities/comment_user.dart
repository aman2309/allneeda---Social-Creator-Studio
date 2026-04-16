/// Comment user entity (for Comment_by field)
class CommentUser {
  const CommentUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.phoneNo,
    this.userId,
    this.email,
    this.bio,
    this.userImage,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String? phoneNo;
  final int? userId;
  final String? email;
  final String? bio;
  final String? userImage;

  String get fullName => '$firstName $lastName'.trim();
}
