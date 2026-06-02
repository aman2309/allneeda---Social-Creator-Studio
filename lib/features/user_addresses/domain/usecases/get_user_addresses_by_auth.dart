import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_address.dart';
import '../repositories/user_address_repository.dart';

/// Use case for getting user addresses by authenticated user
class GetUserAddressesByAuth {
  const GetUserAddressesByAuth(this.repository);

  final UserAddressRepository repository;

  Future<Either<Failure, List<UserAddress>>> call({
    int page = 1,
    int limit = 10,
  }) async {
    return await repository.getUserAddressesByAuth(
      page: page,
      limit: limit,
    );
  }
}



