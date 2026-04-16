import 'city.dart';
import 'country.dart';
import 'state.dart';

/// User address entity
class UserAddress {
  const UserAddress({
    required this.id,
    required this.googleAddress,
    required this.address,
    required this.setDefault,
    this.city,
    this.state,
    this.country,
    required this.zipcode,
    required this.status,
    required this.userAddressId,
    this.userId,
    this.nickName,
    this.addressType,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String googleAddress;
  final String address;
  final bool setDefault;
  final City? city;
  final State? state;
  final Country? country;
  final String zipcode;
  final bool status;
  final int userAddressId;
  final int? userId;
  final String? nickName;
  final String? addressType;
  final Map<String, dynamic>? createdBy;
  final Map<String, dynamic>? updatedBy;
  final String? createdAt;
  final String? updatedAt;
}



