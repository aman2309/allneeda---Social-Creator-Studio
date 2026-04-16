import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/user_address_repository.dart';

/// Use case for deleting a user address
class DeleteUserAddress {
  const DeleteUserAddress(this.repository);

  final UserAddressRepository repository;

  Future<Either<Failure, void>> call(int addressId) async {
    return await repository.deleteUserAddress(addressId);
  }
}
