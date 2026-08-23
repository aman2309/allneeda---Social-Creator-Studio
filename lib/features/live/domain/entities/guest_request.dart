class GuestRequest {
  final String requestId;
  final String userId;
  final String status;
  final bool isMuted;
  final DateTime? joinedAt;
  final DateTime? leftAt;
  final RequestUser user;

  GuestRequest({
    required this.requestId,
    required this.userId,
    required this.status,
    required this.isMuted,
    required this.joinedAt,
    required this.leftAt,
    required this.user,
  });
}

class RequestUser {
  final String id;
  final int userId;
  final String firstName;
  final String lastName;
  final String? email;

  RequestUser({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    this.email,
  });

  String get fullName => "$firstName $lastName".trim();
}
