import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/account_center_repository.dart';

/// Use case for skipping the interests step (`PUT /user/interests` with
/// `{ skip: true }`).
class SkipInterests {
  SkipInterests(this.repository);

  final AccountCenterRepository repository;

  Future<Either<Failure, Unit>> call() {
    return repository.skipInterests();
  }
}
