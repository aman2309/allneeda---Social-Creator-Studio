class LiveViewer {
  final String id;
  final String userId;
  final String status;
  final bool isMuted;
  final DateTime? joinedAt;
  final DateTime? leftAt;
  final LiveViewerUser user;

  LiveViewer({
    required this.id,
    required this.userId,
    required this.status,
    required this.isMuted,
    this.joinedAt,
    this.leftAt,
    required this.user,
  });
}

class LiveViewerUser {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final int userId;

  LiveViewerUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.userId,
  });

  String get fullName => "$firstName ${lastName.trim()}".trim();
}
