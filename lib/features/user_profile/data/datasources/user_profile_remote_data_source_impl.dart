// import 'dart:nativewrappers/_internal/vm/lib/typed_data_patch.dart';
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
  // Future<String> getUserQrCodeImage(int userId) async {
  //   try {
  //     final response =
  //         await _dioClient.get(ApiEndpoints.getUserQrCodeImage(userId));
  //
  //     if (response.statusCode == 200) {
  //       final data = response.data;
  //
  //       // API may return raw Base64 string or a wrapped response
  //       if (data is String) {
  //         return data;
  //       }
  //
  //       if (data is Map<String, dynamic>) {
  //         final value = data['data'] ?? data['qr'] ?? data['image'];
  //         if (value is String && value.isNotEmpty) {
  //           return value;
  //         }
  //       }
  //
  //       throw const ServerException('Invalid QR code image response');
  //     } else {
  //       throw ServerException(
  //         'Failed to get user QR code image',
  //         statusCode: response.statusCode,
  //       );
  //     }
  //   } on DioException catch (e) {
  //     if (e.response?.statusCode == 404) {
  //       throw const NotFoundException('QR code image not found');
  //     } else if (e.type == DioExceptionType.connectionTimeout ||
  //         e.type == DioExceptionType.sendTimeout ||
  //         e.type == DioExceptionType.receiveTimeout ||
  //         e.type == DioExceptionType.connectionError) {
  //       throw NetworkException(e.message ?? 'Network error occurred');
  //     } else {
  //       throw ServerException(
  //         e.response?.data?['message'] as String? ??
  //             e.message ??
  //             'Server error occurred',
  //         statusCode: e.response?.statusCode,
  //       );
  //     }
  //   } catch (e) {
  //     if (e is ServerException ||
  //         e is NotFoundException ||
  //         e is NetworkException) {
  //       rethrow;
  //     }
  //     throw ServerException(e.toString());
  //   }
  // }
  // @override
  // Future<String> getUserQrCodeImage(int userId) async {
  //   try {
  //     final response =
  //     await _dioClient.get(ApiEndpoints.getUserQrCodeImage(userId));
  //
  //     debugPrint("🔍 QR API STATUS: ${response.statusCode}");
  //     debugPrint("🔍 QR API RESPONSE: ${response.data}");
  //
  //     if (response.statusCode == 200) {
  //       final data = response.data;
  //
  //       // ✅ Case 1: Direct string (rare)
  //       if (data is String) {
  //         debugPrint("✅ QR direct string");
  //         return data;
  //       }
  //
  //       // ✅ Case 2: Proper API response
  //       if (data is Map<String, dynamic>) {
  //         final inner = data['data'];
  //
  //         if (inner is Map<String, dynamic>) {
  //           // 🔥 MAIN FIX (IMPORTANT)
  //           final qr =
  //               inner['qrCode'] ?? inner['qrCodeBase64'];
  //
  //           debugPrint("✅ QR extracted: $qr");
  //
  //           if (qr is String && qr.isNotEmpty) {
  //             return qr;
  //           }
  //         }
  //       }
  //
  //       debugPrint("❌ Invalid QR response structure");
  //       throw const ServerException('Invalid QR code image response');
  //     } else {
  //       throw ServerException(
  //         'Failed to get user QR code image',
  //         statusCode: response.statusCode,
  //       );
  //     }
  //   } on DioException catch (e) {
  //     debugPrint("❌ QR API ERROR: ${e.message}");
  //
  //     if (e.response?.statusCode == 404) {
  //       throw const NotFoundException('QR code image not found');
  //     } else if (e.type == DioExceptionType.connectionTimeout ||
  //         e.type == DioExceptionType.sendTimeout ||
  //         e.type == DioExceptionType.receiveTimeout ||
  //         e.type == DioExceptionType.connectionError) {
  //       throw NetworkException(e.message ?? 'Network error occurred');
  //     } else {
  //       throw ServerException(
  //         e.response?.data?['message'] as String? ??
  //             e.message ??
  //             'Server error occurred',
  //         statusCode: e.response?.statusCode,
  //       );
  //     }
  //   } catch (e) {
  //     debugPrint("❌ QR UNKNOWN ERROR: $e");
  //
  //     if (e is ServerException ||
  //         e is NotFoundException ||
  //         e is NetworkException) {
  //       rethrow;
  //     }
  //     throw ServerException(e.toString());
  //   }
  // }
  @override
  Future<Uint8List> getUserQrCodeImage(int userId) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getUserQrCodeImage(userId),
        options: Options(
          responseType: ResponseType.bytes, // 🔥 MUST
        ),
      );

      if (response.statusCode == 200) {
        final bytes = response.data;

        debugPrint("✅ QR BYTES LENGTH: ${bytes.length}");

        return Uint8List.fromList(bytes);
      } else {
        throw ServerException(
          'Failed to get user QR code image',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      debugPrint("❌ QR ERROR: $e");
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
