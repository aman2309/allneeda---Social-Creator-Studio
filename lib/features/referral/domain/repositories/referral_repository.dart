import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/referral_apply_result.dart';
import '../entities/referral_code_details.dart';
import '../entities/referral_screen.dart';
import '../entities/referral_send_invite_result.dart';

abstract class ReferralRepository {
  Future<Either<Failure, ReferralScreenData>> getReferralScreen({
    int frequentLimit = 4,
    int allLimit = 20,
  });

  Future<Either<Failure, ReferralCodeDetails>> getReferralCode(String code);

  Future<Either<Failure, ReferralApplyResult>> applyReferralCode(
    String referralCode,
  );

  Future<Either<Failure, ReferralSendInviteResult>> sendReferralInvite({
    required List<int> recipientUserIds,
    String? message,
  });
}
