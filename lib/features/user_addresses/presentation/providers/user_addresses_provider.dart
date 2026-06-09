import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user_address.dart';
import '../../domain/usecases/create_user_address.dart';
import '../../domain/usecases/delete_user_address.dart';
import '../../domain/usecases/get_user_addresses_by_auth.dart';
import '../../domain/usecases/update_user_address.dart';

/// Provider for user addresses
class UserAddressesProvider extends ChangeNotifier {
  UserAddressesProvider(
    this._getUserAddressesByAuth,
    this._createUserAddress,
    this._updateUserAddress,
    this._deleteUserAddress,
  );

  final GetUserAddressesByAuth _getUserAddressesByAuth;
  final CreateUserAddress _createUserAddress;
  final UpdateUserAddress _updateUserAddress;
  final DeleteUserAddress _deleteUserAddress;

  bool _isLoading = false;
  bool _isCreating = false;
  bool _isUpdating = false;
  bool _isDeleting = false;
  Failure? _error;
  List<UserAddress> _userAddresses = [];

  bool get isLoading => _isLoading;
  bool get isCreating => _isCreating;
  bool get isUpdating => _isUpdating;
  bool get isDeleting => _isDeleting;
  Failure? get error => _error;
  List<UserAddress> get userAddresses => _userAddresses;

  Future<void> loadUserAddresses({int page = 1, int limit = 10}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getUserAddressesByAuth(page: page, limit: limit);

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (addresses) {
        _userAddresses = addresses;
        _isLoading = false;
      },
    );

    notifyListeners();
  }

  Future<bool> createAddress(Map<String, dynamic> data) async {
    _isCreating = true;
    _error = null;
    notifyListeners();

    final result = await _createUserAddress(data);

    bool success = false;
    result.fold(
      (failure) {
        _error = failure;
        _isCreating = false;
      },
      (newAddress) {
        // Add the new address to the list
        _userAddresses.insert(0, newAddress);
        _isCreating = false;
        success = true;
      },
    );

    notifyListeners();
    return success;
  }

  Future<bool> updateAddress({
    required int addressId,
    required Map<String, dynamic> data,
  }) async {
    _isUpdating = true;
    _error = null;
    notifyListeners();

    final result = await _updateUserAddress(
      addressId: addressId,
      data: data,
    );

    bool success = false;
    result.fold(
      (failure) {
        _error = failure;
        _isUpdating = false;
      },
      (updatedAddress) {
        // Update the address in the list
        final index = _userAddresses.indexWhere(
          (addr) => addr.userAddressId == addressId,
        );
        if (index != -1) {
          _userAddresses[index] = updatedAddress;
        }
        _isUpdating = false;
        success = true;
      },
    );

    notifyListeners();
    return success;
  }

  Future<bool> deleteAddress(int addressId) async {
    _isDeleting = true;
    _error = null;
    notifyListeners();

    final result = await _deleteUserAddress(addressId);

    bool success = false;
    result.fold(
      (failure) {
        _error = failure;
        _isDeleting = false;
      },
      (_) {
        // Remove the address from the list
        _userAddresses.removeWhere(
          (addr) => addr.userAddressId == addressId,
        );
        _isDeleting = false;
        success = true;
      },
    );

    notifyListeners();
    return success;
  }

  Future<bool> setDefaultAddress(int addressId) async {
    // Find the address to set as default
    final address = _userAddresses.firstWhere(
      (addr) => addr.userAddressId == addressId,
      orElse: () => throw Exception('Address not found'),
    );

    // Update with setDefault = true
    return await updateAddress(
      addressId: addressId,
      data: {
        'GoogleAddress': address.googleAddress,
        'Address': address.address,
        'setDefult': true, // Note the API uses 'setDefult' (typo in backend)
        if (address.zipcode.isNotEmpty) 'zipcode': address.zipcode,
      },
    );
  }
}



