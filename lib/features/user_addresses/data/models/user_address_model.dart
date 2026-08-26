import '../../domain/entities/user_address.dart';
import 'city_model.dart';
import 'state_model.dart';
import 'country_model.dart';

/// User address data model
class UserAddressModel extends UserAddress {
  const UserAddressModel({
    required super.id,
    required super.googleAddress,
    required super.address,
    required super.setDefault,
    super.city,
    super.state,
    super.country,
    required super.zipcode,
    required super.status,
    required super.userAddressId,
    super.userId,
    super.nickName,
    super.addressType,
    super.createdBy,
    super.updatedBy,
    super.createdAt,
    super.updatedAt,
  });

  factory UserAddressModel.fromJson(Map<String, dynamic> json) {
    // Handle user_id which can be an int or an object with user_id field
    int? userId;
    if (json['user_id'] != null) {
      if (json['user_id'] is int) {
        userId = json['user_id'] as int;
      } else if (json['user_id'] is Map<String, dynamic>) {
        final userObj = json['user_id'] as Map<String, dynamic>;
        userId = userObj['user_id'] as int?;
      }
    }

    // Parse City if present and not null
    CityModel? city;
    final cityData = json['City'] ?? json['city'];
    if (cityData != null &&
        cityData is Map<String, dynamic> &&
        cityData.isNotEmpty) {
      try {
        city = CityModel.fromJson(cityData);
      } catch (e) {
        // If parsing fails, city remains null
        city = null;
      }
    }

    // Parse State if present and not null
    StateModel? state;
    final stateData = json['State'] ?? json['state'];
    if (stateData != null &&
        stateData is Map<String, dynamic> &&
        stateData.isNotEmpty) {
      try {
        state = StateModel.fromJson(stateData);
      } catch (e) {
        // If parsing fails, state remains null
        state = null;
      }
    }

    // Parse Country if present and not null
    CountryModel? country;
    final countryData = json['Country'] ?? json['country'];
    if (countryData != null &&
        countryData is Map<String, dynamic> &&
        countryData.isNotEmpty) {
      try {
        country = CountryModel.fromJson(countryData);
      } catch (e) {
        // If parsing fails, country remains null
        country = null;
      }
    }

    return UserAddressModel(
      id: json['_id'] as String? ?? json['id'] as String,
      googleAddress:
          json['GoogleAddress'] as String? ??
          json['googleAddress'] as String? ??
          '',
      address: json['Address'] as String? ?? json['address'] as String? ?? '',
      setDefault:
          json['setDefult'] as bool? ?? json['setDefault'] as bool? ?? false,
      city: city,
      state: state,
      country: country,
      zipcode: json['zipcode'] as String? ?? '',
      status: json['Status'] as bool? ?? json['status'] as bool? ?? true,
      userAddressId:
          json['User_Address_id'] as int? ?? json['userAddressId'] as int? ?? 0,
      userId: userId,
      nickName: json['nickName'] as String?,
      addressType: json['addressType'] as String?,
      createdBy: json['created_by'] as Map<String, dynamic>?,
      updatedBy: json['updated_by'] as Map<String, dynamic>?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'GoogleAddress': googleAddress,
      'Address': address,
      'setDefult': setDefault,
      if (city != null) 'City': (city as CityModel).toJson(),
      if (state != null) 'State': (state as StateModel).toJson(),
      if (country != null) 'Country': (country as CountryModel).toJson(),
      'zipcode': zipcode,
      'Status': status,
      'User_Address_id': userAddressId,
      if (userId != null) 'user_id': userId,
      if (nickName != null) 'nickName': nickName,
      if (addressType != null) 'addressType': addressType,
      if (createdBy != null) 'created_by': createdBy,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    };
  }
}
