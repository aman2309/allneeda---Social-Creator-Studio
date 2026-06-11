import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/referral_code_details.dart';
import '../repositories/referral_repository.dart';

class GetReferralCode {
  const GetReferralCode(this._repository);

  final ReferralRepository _repository;

  Future<Either<Failure, ReferralCodeDetails>> call(String code) {
    return _repository.getReferralCode(code);
  }
}
