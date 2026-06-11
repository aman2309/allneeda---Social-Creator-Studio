import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../entities/referral_screen.dart';
import '../repositories/referral_repository.dart';

class GetReferralScreen {
  const GetReferralScreen(this._repository);

  final ReferralRepository _repository;

  Future<Either<Failure, ReferralScreenData>> call(GetReferralScreenParams params) {
    return _repository.getReferralScreen(
      frequentLimit: params.frequentLimit,
      allLimit: params.allLimit,
    );
  }
}

class GetReferralScreenParams extends Equatable {
  const GetReferralScreenParams({
    this.frequentLimit = 4,
    this.allLimit = 20,
  });

  final int frequentLimit;
  final int allLimit;

  @override
  List<Object?> get props => [frequentLimit, allLimit];
}
