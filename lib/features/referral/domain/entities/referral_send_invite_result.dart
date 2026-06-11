import 'package:equatable/equatable.dart';

import 'referral_contact.dart';
import 'referral_share.dart';

class ReferralSendInviteResult extends Equatable {
  const ReferralSendInviteResult({
    required this.recipients,
    required this.message,
    required this.share,
  });

  final List<ReferralContact> recipients;
  final String message;
  final ReferralShareInfo share;

  @override
  List<Object?> get props => [recipients, message, share];
}
