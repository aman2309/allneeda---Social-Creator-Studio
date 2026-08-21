import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/account_center_repository.dart';

/// Use case for saving the user's selected interests
/// (`PUT /user/interests`).
class UpdateInterests {
  UpdateInterests(this.repository);

  final AccountCenterRepository repository;

  Future<Either<Failure, Unit>> call(List<String> interests) {
    return repository.updateInterests(interests);
  }
}
