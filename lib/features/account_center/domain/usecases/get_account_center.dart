import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/account_center_data.dart';
import '../repositories/account_center_repository.dart';

/// Use case for loading the Account Center (`GET /user/accountCenter`).
class GetAccountCenter {
  GetAccountCenter(this.repository);

  final AccountCenterRepository repository;

  Future<Either<Failure, AccountCenterData>> call() {
    return repository.getAccountCenter();
  }
}
