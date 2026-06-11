import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/referral_apply_result.dart';
import '../repositories/referral_repository.dart';

class ApplyReferralCode {
  const ApplyReferralCode(this._repository);

  final ReferralRepository _repository;

  Future<Either<Failure, ReferralApplyResult>> call(String referralCode) {
    return _repository.applyReferralCode(referralCode);
  }
}
