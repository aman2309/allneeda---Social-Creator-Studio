import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_address.dart';
import '../repositories/user_address_repository.dart';

/// Use case for updating a user address
class UpdateUserAddress {
  const UpdateUserAddress(this.repository);

  final UserAddressRepository repository;

  Future<Either<Failure, UserAddress>> call({
    required int addressId,
    required Map<String, dynamic> data,
  }) async {
    return await repository.updateUserAddress(
      addressId: addressId,
      data: data,
    );
  }
}
