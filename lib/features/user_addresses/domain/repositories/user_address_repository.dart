import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_address.dart';

/// Repository interface for user addresses
abstract class UserAddressRepository {
  Future<Either<Failure, List<UserAddress>>> getUserAddressesByAuth({
    int page = 1,
    int limit = 10,
  });

  Future<Either<Failure, UserAddress>> createUserAddress(
    Map<String, dynamic> data,
  );

  Future<Either<Failure, UserAddress>> updateUserAddress({
    required int addressId,
    required Map<String, dynamic> data,
  });

  Future<Either<Failure, void>> deleteUserAddress(int addressId);
}



