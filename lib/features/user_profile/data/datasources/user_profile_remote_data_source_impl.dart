// import 'dart:nativewrappers/_internal/vm/lib/typed_data_patch.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/user_profile.dart';
import '../models/user_profile_model.dart';
import '../../domain/usecases/update_user_profile.dart';
import 'user_profile_remote_data_source.dart';

/// User profile remote data source implementation
class UserProfileRemoteDataSourceImpl implements UserProfileRemoteDataSource {
  UserProfileRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<UserProfileResponse> getUserProfileById(String userId) async {
    if (userId.isEmpty) {
      throw const ServerException('User ID is required');
    }
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getUserProfileById(userId),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return UserProfileResponseModel.fromJson(data);
      } else {
        throw ServerException(
          'Failed to get user profile',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('User profile not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        throw ServerException(
          e.response?.data?['message'] as String? ??
              e.message ??
              'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e) {
      if (e is ServerException ||
          e is NotFoundException ||
          e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<UserProfileResponse> getUserProfileByAuth() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.getUserProfileByAuth);

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return UserProfileResponseModel.fromJson(data);
      } else {
        throw ServerException(
          'Failed to get user profile',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('User profile not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        throw ServerException(
          e.response?.data?['message'] as String? ??
              e.message ??
              'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e) {
      if (e is ServerException ||
          e is NotFoundException ||
          e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<UserProfileResponse> updateUserProfile(
    UpdateUserProfileParams params,
  ) async {
    try {
      // Format DOB as YYYY-MM-DD
      final dobFormatted =
          '${params.dob.year}-${params.dob.month.toString().padLeft(2, '0')}-${params.dob.day.toString().padLeft(2, '0')}';

      final response = await _dioClient.put(
        ApiEndpoints.updateUserProfile,
        data: {
          'firstName': params.firstName,
          'lastName': params.lastName,
          'phoneNo': params.phoneNo,
          'dob': dobFormatted,
          if (params.bio != null && params.bio!.isNotEmpty) 'Bio': params.bio,
          if (params.email != null && params.email!.isNotEmpty)
            'Email': params.email,
          if (params.address != null && params.address!.isNotEmpty)
            'address': params.address,
          if (params.personType != null && params.personType!.isNotEmpty)
            'personType': params.personType,
          if (params.hobby != null && params.hobby!.isNotEmpty)
            'hobby': params.hobby,
          // Only include user_image when explicitly updating it; omit when null to preserve existing
          if (params.userImage != null) 'user_image': params.userImage!,
          if (params.country != null && params.country!.isNotEmpty)
            'country': params.country,
          // Visibility policies: Everyone, Friends, Only Me
          if (params.firstNamePolicies != null)
            'firstNamePolicies': params.firstNamePolicies,
          if (params.lastNamePolicies != null)
            'lastNamePolicies': params.lastNamePolicies,
          if (params.phoneNoPolicies != null)
            'phoneNoPolicies': params.phoneNoPolicies,
          if (params.dobPolicies != null) 'dobPolicies': params.dobPolicies,
          if (params.emailPolicies != null)
            'emailPolicies': params.emailPolicies,
          if (params.addressPolicies != null)
            'addressPolicies': params.addressPolicies,
          if (params.hobbyPolicies != null)
            'hobbyPolicies': params.hobbyPolicies,
          if (params.bioPolicies != null) 'bioPolicies': params.bioPolicies,
          if (params.personTypePolicies != null)
            'personTypePolicies': params.personTypePolicies,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return UserProfileResponseModel.fromJson(data);
      } else {
        throw ServerException(
          'Failed to update user profile',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        throw ServerException(
          e.response?.data?['message'] as String? ??
              e.message ??
              'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e) {
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<Uint8List> getUserQrCodeImage(int userId) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getUserQrCodeImage(userId),
      );

      if (response.statusCode != 200) {
        throw ServerException(
          'Failed to get user QR code image',
          statusCode: response.statusCode,
        );
      }

      final responseData = response.data;

      if (responseData is! Map) {
        throw const ServerException('Invalid QR code response');
      }

      final success = responseData['success'] == true;

      if (!success) {
        final message = responseData['message']?.toString().trim();

        throw ServerException(
          message != null && message.isNotEmpty
              ? message
              : 'Failed to generate QR code',
        );
      }

      final data = responseData['data'];

      if (data is! Map) {
        throw const ServerException('QR code data is missing');
      }

      // Prefer qrCodeBase64 because it contains only Base64.
      // Fallback to qrCode because it contains:
      // data:image/png;base64,...
      String? base64String;

      final qrCodeBase64 = data['qrCodeBase64']?.toString().trim();

      if (qrCodeBase64 != null && qrCodeBase64.isNotEmpty) {
        base64String = qrCodeBase64;
      } else {
        final qrCode = data['qrCode']?.toString().trim();

        if (qrCode != null && qrCode.isNotEmpty) {
          base64String = qrCode;
        }
      }

      if (base64String == null || base64String.isEmpty) {
        throw const ServerException('QR code image data is missing');
      }

      // Handle both:
      //
      // iVBORw0KGgo...
      //
      // and:
      //
      // data:image/png;base64,iVBORw0KGgo...
      if (base64String.contains(',')) {
        base64String = base64String.split(',').last.trim();
      }

      // Remove accidental whitespace/new lines.
      base64String = base64String.replaceAll(RegExp(r'\s+'), '');

      try {
        final bytes = base64Decode(base64String);

        if (bytes.isEmpty) {
          throw const FormatException('Decoded QR image is empty');
        }

        final qrBytes = Uint8List.fromList(bytes);

        debugPrint(
          '✅ QR CODE LOADED SUCCESSFULLY: '
          '${qrBytes.length} bytes',
        );

        return qrBytes;
      } on FormatException catch (e) {
        debugPrint('❌ QR BASE64 DECODE ERROR: $e');

        throw const ServerException('Invalid QR code image data');
      }
    } on DioException catch (e) {
      debugPrint('❌ QR API ERROR: ${e.message}');

      if (e.response?.statusCode == 404) {
        throw const NotFoundException('QR code not found');
      }

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      }

      final responseData = e.response?.data;

      String message = 'Failed to get QR code';

      if (responseData is Map) {
        final apiMessage = responseData['message'];

        if (apiMessage is String && apiMessage.trim().isNotEmpty) {
          message = apiMessage.trim();
        }
      }

      throw ServerException(message, statusCode: e.response?.statusCode);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      debugPrint('❌ QR ERROR: $e');

      throw ServerException(e.toString());
    }
  }

  @override
  Future<Map<String, dynamic>> scanUserQrCode(String code) async {
    if (code.trim().isEmpty) {
      throw const ServerException('QR code is empty');
    }

    try {
      final response = await _dioClient.post(
        ApiEndpoints.scanUserQrCode,
        data: {'code': code.trim()},
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data is Map<String, dynamic>) {
          return data;
        }

        throw const ServerException('Invalid QR scan response');
      }

      throw ServerException(
        'Failed to scan QR code',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Profile not found');
      }

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      }

      final responseData = e.response?.data;

      String message = 'Unable to scan QR code';

      if (responseData is Map) {
        final apiMessage = responseData['message'];

        if (apiMessage is String && apiMessage.isNotEmpty) {
          message = apiMessage;
        }
      }

      throw ServerException(message, statusCode: e.response?.statusCode);
    } catch (e) {
      if (e is ServerException ||
          e is NotFoundException ||
          e is NetworkException) {
        rethrow;
      }

      throw ServerException(e.toString());
    }
  }

  @override
  Future<UsersResponseModel> getAllUsersOtherThanFriends({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getAllUsersOtherThanFriends,
        queryParameters: {'page': page, 'limit': limit},
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return UsersResponseModel.fromJson(data);
      } else {
        throw ServerException(
          'Failed to get users other than friends',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        throw ServerException(
          e.response?.data?['message'] as String? ??
              e.message ??
              'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e) {
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<UsersResponseModel> getPeopleYouMayKnow(String userId) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getPeopleYouMayKnow(userId),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return UsersResponseModel.fromJson(data);
      }
      throw ServerException(
        'Failed to get people you may know',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      }
      throw ServerException(
        e.response?.data?['message'] as String? ??
            e.message ??
            'Server error occurred',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> deactivateUser(int userId) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.updateUserProfileLegacy(userId),
        data: {'status': false},
      );

      if (response.statusCode != 200) {
        throw ServerException(
          'Failed to deactivate user',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      }
      throw ServerException(
        e.response?.data?['message'] as String? ??
            e.message ??
            'Server error occurred',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> deleteUser(String userId) async {
    try {
      final response = await _dioClient.delete(ApiEndpoints.deleteUser(userId));

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException(
          'Failed to delete user',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      }
      throw ServerException(
        e.response?.data?['message'] as String? ??
            e.message ??
            'Server error occurred',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }
}
