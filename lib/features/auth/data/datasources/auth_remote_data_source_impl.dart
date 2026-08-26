import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/validation_error.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/otp_response.dart';
import '../../domain/entities/update_location_response.dart';
import '../../domain/entities/user_login_response.dart';
import '../../domain/entities/user_registration_response.dart';
import '../../domain/entities/verify_otp_response.dart';
import '../models/otp_response_model.dart';
import '../models/update_location_response_model.dart';
import '../models/user_login_response_model.dart';
import '../models/user_registration_response_model.dart';
import '../models/verify_otp_response_model.dart';
import 'auth_remote_data_source.dart';

/// Authentication remote data source implementation
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<UserLoginResponse> checkUserLogin(
    String phoneNo,
    String countryCode,
  ) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.userLogin,
        data: {'phoneNo': phoneNo, 'countryCode': countryCode},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        return UserLoginResponseModel.fromJson(data);
      } else {
        throw ServerException(
          'Failed to check user login',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('User not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        // Check for validation errors
        final responseData = e.response?.data;
        if (responseData is Map<String, dynamic>) {
          final errorsList = responseData['errors'];
          if (errorsList is List && errorsList.isNotEmpty) {
            final firstError = errorsList.first;
            if (firstError is Map<String, dynamic> &&
                firstError.containsKey('field') &&
                firstError.containsKey('message')) {
              // This is a validation error
              final validationErrors = <ValidationError>[];
              for (final errorItem in errorsList) {
                if (errorItem is Map<String, dynamic>) {
                  validationErrors.add(
                    ValidationError(
                      field: errorItem['field'] as String? ?? '',
                      message: errorItem['message'] as String? ?? '',
                      value: errorItem['value'],
                    ),
                  );
                }
              }
              throw ValidationException(
                responseData['message'] as String? ?? 'Validation failed',
                errors: validationErrors,
              );
            }
          }
        }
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
  Future<UserLoginResponse> checkUserEmailLogin(String email) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.userLogin,
        data: {'email': email},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        return UserLoginResponseModel.fromJson(data);
      } else {
        throw ServerException(
          'Failed to check email login',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('User not found');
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
    }
  }

  @override
  Future<VerifyOtpResponse> loginWithEmail(
    String email,
    String password,
  ) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.userLogin,
        data: {'email': email, 'password': password},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        return VerifyOtpResponseModel.fromJson(data);
      } else {
        throw ServerException(
          'Failed to login with email',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('User not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        final responseData = e.response?.data;
        if (responseData is Map<String, dynamic>) {
          final errorsList = responseData['errors'];
          if (errorsList is List && errorsList.isNotEmpty) {
            final firstError = errorsList.first;
            if (firstError is Map<String, dynamic> &&
                firstError.containsKey('field') &&
                firstError.containsKey('message')) {
              final validationErrors = <ValidationError>[];
              for (final errorItem in errorsList) {
                if (errorItem is Map<String, dynamic>) {
                  validationErrors.add(
                    ValidationError(
                      field: errorItem['field'] as String? ?? '',
                      message: errorItem['message'] as String? ?? '',
                      value: errorItem['value'],
                    ),
                  );
                }
              }
              throw ValidationException(
                responseData['message'] as String? ?? 'Validation failed',
                errors: validationErrors,
              );
            }
          }
        }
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
          e is NetworkException ||
          e is ValidationException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<OtpResponse> sendOTP(
    String phoneNumber, {
    String? deviceId,
    String? platform,
    String? appVersion,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.sendOTP,
        data: {
          'phoneNumber': phoneNumber,
          if (deviceId != null || platform != null || appVersion != null)
            'deviceInfo': {
              if (deviceId != null) 'deviceId': deviceId,
              if (platform != null) 'platform': platform,
              if (appVersion != null) 'version': appVersion,
            },
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        return OtpResponseModel.fromJson(data);
      } else {
        throw ServerException(
          'Failed to send OTP',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('OTP service not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        // Check for validation errors
        final responseData = e.response?.data;
        if (responseData is Map<String, dynamic>) {
          final errorsList = responseData['errors'];
          if (errorsList is List && errorsList.isNotEmpty) {
            final firstError = errorsList.first;
            if (firstError is Map<String, dynamic> &&
                firstError.containsKey('field') &&
                firstError.containsKey('message')) {
              // This is a validation error
              final validationErrors = <ValidationError>[];
              for (final errorItem in errorsList) {
                if (errorItem is Map<String, dynamic>) {
                  validationErrors.add(
                    ValidationError(
                      field: errorItem['field'] as String? ?? '',
                      message: errorItem['message'] as String? ?? '',
                      value: errorItem['value'],
                    ),
                  );
                }
              }
              throw ValidationException(
                responseData['message'] as String? ?? 'Validation failed',
                errors: validationErrors,
              );
            }
          }
        }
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
  Future<OtpResponse> resendOTP(
    String phoneNo,
    String countryCode,
    String role,
  ) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.resendOtp,
        data: {'phoneNo': phoneNo, 'countryCode': countryCode, 'role': role},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        return OtpResponseModel.fromJson(data);
      } else {
        throw ServerException(
          'Failed to resend OTP',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Resend OTP service not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        // Check for validation errors
        final responseData = e.response?.data;
        if (responseData is Map<String, dynamic>) {
          final errorsList = responseData['errors'];
          if (errorsList is List && errorsList.isNotEmpty) {
            final firstError = errorsList.first;
            if (firstError is Map<String, dynamic> &&
                firstError.containsKey('field') &&
                firstError.containsKey('message')) {
              // This is a validation error
              final validationErrors = <ValidationError>[];
              for (final errorItem in errorsList) {
                if (errorItem is Map<String, dynamic>) {
                  validationErrors.add(
                    ValidationError(
                      field: errorItem['field'] as String? ?? '',
                      message: errorItem['message'] as String? ?? '',
                      value: errorItem['value'],
                    ),
                  );
                }
              }
              throw ValidationException(
                responseData['message'] as String? ?? 'Validation failed',
                errors: validationErrors,
              );
            }
          }
        }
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

  // @override
  // Future<VerifyOtpResponse> verifyOTP(
  //     String phoneNo,
  //     String countryCode,
  //     String otp, {
  //       String? email,
  //       String role = 'User',
  //       List<String> hobby = const [],
  //     }) async {
  //   try {
  //     final response = await _dioClient.post(
  //       ApiEndpoints.verifyOTP,
  //       data: {
  //         'phoneNo': phoneNo,
  //         'countryCode': countryCode,
  //         'otp': otp,
  //         'email':email,
  //         'role': role,
  //         'hobby': hobby.isEmpty ? ['', ''] : hobby,
  //       },
  //     );
  //
  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       final data = response.data as Map<String, dynamic>;
  //       return VerifyOtpResponseModel.fromJson(data);
  //     } else {
  //       throw ServerException(
  //         'Failed to verify OTP',
  //         statusCode: response.statusCode,
  //       );
  //     }
  //   } on DioException catch (e) {
  //     if (e.response?.statusCode == 404) {
  //       throw const NotFoundException('OTP verification failed');
  //     } else if (e.type == DioExceptionType.connectionTimeout ||
  //         e.type == DioExceptionType.sendTimeout ||
  //         e.type == DioExceptionType.receiveTimeout ||
  //         e.type == DioExceptionType.connectionError) {
  //       throw NetworkException(e.message ?? 'Network error occurred');
  //     } else {
  //       // Check for validation errors
  //       final responseData = e.response?.data;
  //       if (responseData is Map<String, dynamic>) {
  //         final errorsList = responseData['errors'];
  //         if (errorsList is List && errorsList.isNotEmpty) {
  //           final firstError = errorsList.first;
  //           if (firstError is Map<String, dynamic> &&
  //               firstError.containsKey('field') &&
  //               firstError.containsKey('message')) {
  //             // This is a validation error
  //             final validationErrors = <ValidationError>[];
  //             for (final errorItem in errorsList) {
  //               if (errorItem is Map<String, dynamic>) {
  //                 validationErrors.add(
  //                   ValidationError(
  //                     field: errorItem['field'] as String? ?? '',
  //                     message: errorItem['message'] as String? ?? '',
  //                     value: errorItem['value'],
  //                   ),
  //                 );
  //               }
  //             }
  //             throw ValidationException(
  //               responseData['message'] as String? ?? 'Validation failed',
  //               errors: validationErrors,
  //             );
  //           }
  //         }
  //       }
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

  @override
  Future<VerifyOtpResponse> verifyOTP(
    String phoneNo,
    String countryCode,
    String otp, {
    String? email,
    String role = 'User',
    List<String> hobby = const [],
  }) async {
    try {
      final Map<String, dynamic> requestData = {
        'otp': otp,
        'role': role,
        'hobby': hobby.isEmpty ? ['', ''] : hobby,
      };

      // Email Login Flow
      if (email != null && email.isNotEmpty) {
        requestData['email'] = email;
      }
      // Phone Login Flow
      else {
        requestData['phoneNo'] = phoneNo;
        requestData['countryCode'] = countryCode;
      }

      debugPrint('🔍 Verify OTP Request: $requestData');

      final response = await _dioClient.post(
        ApiEndpoints.verifyOTP,
        data: requestData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        return VerifyOtpResponseModel.fromJson(data);
      } else {
        throw ServerException(
          'Failed to verify OTP',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('OTP verification failed');
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        final responseData = e.response?.data;

        if (responseData is Map<String, dynamic>) {
          final errorsList = responseData['errors'];

          if (errorsList is List && errorsList.isNotEmpty) {
            final validationErrors = <ValidationError>[];

            for (final errorItem in errorsList) {
              if (errorItem is Map<String, dynamic>) {
                validationErrors.add(
                  ValidationError(
                    field: errorItem['field'] as String? ?? '',
                    message: errorItem['message'] as String? ?? '',
                    value: errorItem['value'],
                  ),
                );
              }
            }

            throw ValidationException(
              responseData['message'] as String? ?? 'Validation failed',
              errors: validationErrors,
            );
          }
        }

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
  Future<UserRegistrationResponse> createUser({
    required String firstName,
    required String lastName,
    String? email,
    required String phoneNo,
    required String countryCode,
    required String dob,
    required bool isAgreeTermsConditions,
    required String password,
    required int roleId,
    required bool status,
    String? userImage,
    List<String> hobby = const [],
  }) async {
    try {
      // final requestData = <String, dynamic>{
      //   'firstName': firstName,
      //   'lastName': lastName,
      //   'phoneNo': phoneNo,
      //   'dob': dob,
      //   'isAgreeTermsConditions': isAgreeTermsConditions,
      //   'role_id': roleId,
      //   'status': status,
      //   'RegistrationType': 'Individual',
      //   'hobby': hobby.isEmpty ? ['', ''] : hobby,
      // };
      final requestData = <String, dynamic>{
        'firstName': firstName,
        'lastName': lastName,
        'phoneNo': phoneNo,
        'countryCode': countryCode,
        'dob': dob,
        'isAgreeTermsConditions': isAgreeTermsConditions,
        'password': password,
        'role_id': roleId,
        'status': status,
        'RegistrationType': 'Individual',
        'hobby': hobby.isEmpty ? ['', ''] : hobby,
        if (email != null && email.isNotEmpty) 'Email': email,
      };
      if (userImage != null && userImage.isNotEmpty) {
        requestData['user_image'] = userImage;
      }

      final response = await _dioClient.post(
        ApiEndpoints.createUser,
        data: requestData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        return UserRegistrationResponseModel.fromJson(data);
      } else {
        throw ServerException(
          'Failed to create user',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('User creation endpoint not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        // Check for validation errors
        final responseData = e.response?.data;
        if (responseData is Map<String, dynamic>) {
          final errorsList = responseData['errors'];
          if (errorsList is List && errorsList.isNotEmpty) {
            final firstError = errorsList.first;
            if (firstError is Map<String, dynamic> &&
                firstError.containsKey('field') &&
                firstError.containsKey('message')) {
              // This is a validation error
              final validationErrors = <ValidationError>[];
              for (final errorItem in errorsList) {
                if (errorItem is Map<String, dynamic>) {
                  validationErrors.add(
                    ValidationError(
                      field: errorItem['field'] as String? ?? '',
                      message: errorItem['message'] as String? ?? '',
                      value: errorItem['value'],
                    ),
                  );
                }
              }
              throw ValidationException(
                responseData['message'] as String? ?? 'Validation failed',
                errors: validationErrors,
              );
            }
          }
        }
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
          e is NetworkException ||
          e is ValidationException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<UpdateLocationResponse> updateLocation(
    List<double> coordinates,
  ) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.updateLocation,
        data: {'coordinates': coordinates},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        return UpdateLocationResponseModel.fromJson(data);
      } else {
        throw ServerException(
          'Failed to update location',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Update location endpoint not found');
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
  Future<void> sendTwilioSMS(String to, String body) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.sendTwilioSMS,
        data: {'to': to, 'body': body},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        if (data['success'] == true) {
          // SMS sent successfully
          return;
        } else {
          throw ServerException(
            data['message'] as String? ?? 'Failed to send SMS',
            statusCode: response.statusCode,
          );
        }
      } else {
        throw ServerException(
          'Failed to send SMS',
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
  Future<Map<String, dynamic>> getDeactivateInfo() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.deactivateAccountInfo);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final raw = response.data;
        if (raw is Map<String, dynamic>) {
          return raw;
        }
        if (raw is Map) {
          return Map<String, dynamic>.from(raw);
        }
        throw ServerException(
          'Invalid deactivate info response',
          statusCode: response.statusCode,
        );
      } else {
        throw ServerException(
          'Failed to load deactivate info',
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
  Future<Map<String, dynamic>> deactivateVerify({
    required String howCanWeImprove,
    required String timeFrame,
    required String reason,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.deactivateVerify,
        data: {
          'howCanWeImprove': howCanWeImprove,
          'timeFrame': timeFrame,
          'reason': reason,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final raw = response.data;
        if (raw is Map<String, dynamic>) return raw;
        if (raw is Map) return Map<String, dynamic>.from(raw);
        return const {};
      } else {
        throw ServerException(
          'Failed to deactivate account',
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
  Future<Map<String, dynamic>> sendOtpForDeactivate(
    String phoneNo,
    String countryCode,
  ) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.sendOtpForDeactivate,
        data: {'phoneNo': phoneNo, 'countryCode': countryCode},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final raw = response.data;
        if (raw is Map<String, dynamic>) return raw;
        if (raw is Map) return Map<String, dynamic>.from(raw);
        return const {};
      } else {
        throw ServerException(
          'Failed to send verification code',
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
  Future<Map<String, dynamic>> verifyOTPForDeactivate(String otp) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.verifyOTPForDeactivate,
        data: {'otp': otp},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final raw = response.data;
        if (raw is Map<String, dynamic>) return raw;
        if (raw is Map) return Map<String, dynamic>.from(raw);
        return const {};
      } else {
        throw ServerException(
          'Failed to verify code',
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
  Future<Map<String, dynamic>> getDeleteAccountInfo() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.deleteAccountInfo);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final raw = response.data;
        if (raw is Map<String, dynamic>) {
          return raw;
        }
        if (raw is Map) {
          return Map<String, dynamic>.from(raw);
        }
        throw ServerException(
          'Invalid delete account info response',
          statusCode: response.statusCode,
        );
      } else {
        throw ServerException(
          'Failed to load delete account info',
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
  Future<Map<String, dynamic>> sendDeleteAccountOtp({
    required String reason,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.deleteAccountSendOtp,
        data: {'reason': reason},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final raw = response.data;
        if (raw is Map<String, dynamic>) return raw;
        if (raw is Map) return Map<String, dynamic>.from(raw);
        return const {};
      } else {
        throw ServerException(
          'Failed to send verification code',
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
  Future<Map<String, dynamic>> verifyDeleteAccountOtp({
    required String otp,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.deleteAccountVerifyOtp,
        data: {'otp': otp},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final raw = response.data;
        if (raw is Map<String, dynamic>) return raw;
        if (raw is Map) return Map<String, dynamic>.from(raw);
        return const {};
      } else {
        throw ServerException(
          'Failed to verify code',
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
  Future<Map<String, dynamic>> confirmDeleteAccount() async {
    try {
      final response = await _dioClient.post(ApiEndpoints.deleteAccountConfirm);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final raw = response.data;
        if (raw is Map<String, dynamic>) return raw;
        if (raw is Map) return Map<String, dynamic>.from(raw);
        return const {};
      } else {
        throw ServerException(
          'Failed to delete account',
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
  Future<OtpResponse> forgotPasswordMobileVerify({
    required String email,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.forgotPasswordMobileVerify,
        data: {'Email': email},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        return OtpResponseModel.fromJson(data);
      }

      throw ServerException(
        response.data?['message'] as String? ??
            'Failed to send verification code',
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
  Future<void> forgotPasswordOtpVerify({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.forgotPasswordOtpVerify,
        data: {'Email': email, 'otp': otp},
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException(
          response.data?['message'] as String? ?? 'Failed to verify OTP',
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
  Future<void> forgotPasswordChangePassword({
    required String email,
    required String newPassword,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.forgotPasswordChangePassword,
        data: {'Email': email, 'newPassword': newPassword},
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException(
          response.data?['message'] as String? ?? 'Failed to reset password',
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
