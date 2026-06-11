import 'package:equatable/equatable.dart';

class ReferralReferrer extends Equatable {
  const ReferralReferrer({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
  });

  final String id;
  final int userId;
  final String firstName;
  final String lastName;

  String get displayName {
    final full = '$firstName $lastName'.trim();
    return full.isEmpty ? 'User' : full;
  }

  @override
  List<Object?> get props => [id, userId, firstName, lastName];
}

class ReferralCodeDetails extends Equatable {
  const ReferralCodeDetails({
    required this.referralCode,
    required this.referrer,
    required this.shareLink,
    required this.deepLink,
  });

  final String referralCode;
  final ReferralReferrer referrer;
  final String shareLink;
  final String deepLink;

  @override
  List<Object?> get props => [referralCode, referrer, shareLink, deepLink];
}
