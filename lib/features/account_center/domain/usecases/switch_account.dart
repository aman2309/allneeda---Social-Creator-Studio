import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/account_auth_session.dart';
import '../repositories/account_center_repository.dart';

/// Use case for switching the active session to another account in the same
/// account group (`POST /auth/switchAccount`).
class SwitchAccount {
  SwitchAccount(this.repository);

  final AccountCenterRepository repository;

  Future<Either<Failure, AccountAuthSession>> call(int userId) {
    return repository.switchAccount(userId);
  }
}
