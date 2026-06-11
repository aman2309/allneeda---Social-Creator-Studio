import 'package:equatable/equatable.dart';

class ReferralShareInfo extends Equatable {
  const ReferralShareInfo({
    required this.referralCode,
    required this.shareLink,
    required this.deepLink,
    required this.shareTitle,
    required this.shareMessage,
  });

  final String referralCode;
  final String shareLink;
  final String deepLink;
  final String shareTitle;
  final String shareMessage;

  @override
  List<Object?> get props => [
        referralCode,
        shareLink,
        deepLink,
        shareTitle,
        shareMessage,
      ];
}
