import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_address.dart';
import '../repositories/user_address_repository.dart';

/// Use case for creating a user address
class CreateUserAddress {
  const CreateUserAddress(this.repository);

  final UserAddressRepository repository;

  Future<Either<Failure, UserAddress>> call(Map<String, dynamic> data) async {
    return await repository.createUserAddress(data);
  }
}
