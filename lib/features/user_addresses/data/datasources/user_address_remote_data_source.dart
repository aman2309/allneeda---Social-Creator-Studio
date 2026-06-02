import '../models/user_address_model.dart';

/// Remote data source interface for user addresses
abstract class UserAddressRemoteDataSource {
  Future<List<UserAddressModel>> getUserAddressesByAuth({
    int page = 1,
    int limit = 10,
  });

  Future<UserAddressModel> createUserAddress(Map<String, dynamic> data);

  Future<UserAddressModel> updateUserAddress({
    required int addressId,
    required Map<String, dynamic> data,
  });

  Future<void> deleteUserAddress(int addressId);
}



