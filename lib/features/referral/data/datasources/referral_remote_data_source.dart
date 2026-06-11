import '../models/referral_models.dart';

abstract class ReferralRemoteDataSource {
  Future<ReferralScreenDataModel> getReferralScreen({
    int frequentLimit = 4,
    int allLimit = 20,
  });

  Future<ReferralCodeDetailsModel> getReferralCode(String code);

  Future<ReferralApplyResultModel> applyReferralCode(String referralCode);

  Future<ReferralSendInviteResultModel> sendReferralInvite({
    required List<int> recipientUserIds,
    String? message,
  });
}
