import 'package:equatable/equatable.dart';

class ReferralApplyResult extends Equatable {
  const ReferralApplyResult({
    required this.referralId,
    required this.status,
    required this.referrerUserId,
    required this.referredUserId,
  });

  final int referralId;
  final bool status;
  final int referrerUserId;
  final int referredUserId;

  @override
  List<Object?> get props => [
    referralId,
    status,
    referrerUserId,
    referredUserId,
  ];
}
