import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/account_auth_session_model.dart';
import '../models/account_center_data_model.dart';
import '../models/create_account_result_model.dart';
import '../models/link_account_otp_model.dart';
import 'account_center_remote_data_source.dart';

class AccountCenterRemoteDataSourceImpl
    implements AccountCenterRemoteDataSource {
  AccountCenterRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<AccountCenterDataModel> getAccountCenter() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.accountCenter);
      final body = _requireSuccessBody(response);
      final data = body['data'] as Map<String, dynamic>? ?? const {};
      return AccountCenterDataModel.fromJson(data);
    } on DioException catch (e) {
      throw _mapDioException(e, fallback: 'Failed to load Account Center');
    }
  }

  @override
  Future<AccountAuthSessionModel> switchAccount(int userId) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.switchAccount,
        data: {'user_id': userId},
      );
      final body = _requireSuccessBody(response);
      final data = body['data'] as Map<String, dynamic>? ?? const {};
      return AccountAuthSessionModel.fromJson(data);
    } on DioException catch (e) {
      throw _mapDioException(e, fallback: 'Failed to switch account');
    }
  }

  @override
  Future<LinkAccountOtpModel> sendLinkAccountOtp(String phoneNo) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.linkAccountSendOtp,
        data: {'phoneNo': phoneNo},
      );
      final body = _requireSuccessBody(response);
      return LinkAccountOtpModel.fromJson(body);
    } on DioException catch (e) {
      throw _mapDioException(e, fallback: 'Failed to send OTP');
    }
  }

  @override
  Future<LinkAccountVerifyResultModel> verifyLinkAccountOtp({
    required String phoneNo,
    required String otp,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.linkAccountVerify,
        data: {'phoneNo': phoneNo, 'otp': otp},
      );
      final body = _requireSuccessBody(response);
      return LinkAccountVerifyResultModel.fromJson(body);
    } on DioException catch (e) {
      throw _mapDioException(e, fallback: 'Failed to verify OTP');
    }
  }

  @override
  Future<CreateAccountResultModel> createAccount({
    required String accountType,
    required String firstName,
    required String lastName,
    required String phoneNo,
    required String email,
    required String dob,
    String? referralCode,
    required bool isAgreeTermsConditions,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.createAccount,
        data: {
          'accountType': accountType,
          'firstName': firstName,
          'lastName': lastName,
          'phoneNo': phoneNo,
          'Email': email,
          'dob': dob,
          if (referralCode != null && referralCode.isNotEmpty)
            'referralCode': referralCode,
          'isAgreeTermsConditions': isAgreeTermsConditions,
        },
      );
      final body = _requireSuccessBody(response);
      return CreateAccountResultModel.fromJson(body);
    } on DioException catch (e) {
      throw _mapDioException(e, fallback: 'Failed to create account');
    }
  }

  @override
  Future<AccountAuthSessionModel> verifySignupOtp({
    required String phoneNo,
    required String email,
    required String phoneOtp,
    required String emailOtp,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.verifySignupOtp,
        data: {
          'phoneNo': phoneNo,
          'Email': email,
          'phoneOtp': phoneOtp,
          'emailOtp': emailOtp,
        },
      );
      final body = _requireSuccessBody(response);
      final data = body['data'] as Map<String, dynamic>? ?? const {};
      return AccountAuthSessionModel.fromJson(data);
    } on DioException catch (e) {
      throw _mapDioException(e, fallback: 'Failed to verify signup OTP');
    }
  }

  @override
  Future<void> updateInterests(List<String> interests) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.updateUserInterests,
        data: {'interests': interests},
      );
      _requireSuccessBody(response);
    } on DioException catch (e) {
      throw _mapDioException(e, fallback: 'Failed to save interests');
    }
  }

  @override
  Future<void> skipInterests() async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.updateUserInterests,
        data: {'skip': true},
      );
      _requireSuccessBody(response);
    } on DioException catch (e) {
      throw _mapDioException(e, fallback: 'Failed to skip interests');
    }
  }

  /// Validates the HTTP status and the API's own `success` flag, returning
  /// the decoded body on success.
  Map<String, dynamic> _requireSuccessBody(Response response) {
    final body = response.data;
    if ((response.statusCode == 200 || response.statusCode == 201) &&
        body is Map<String, dynamic> &&
        body['success'] == true) {
      return body;
    }
    final message = body is Map<String, dynamic>
        ? body['message'] as String?
        : null;
    throw ServerException(
      message ?? 'Unexpected response from server',
      statusCode: response.statusCode,
    );
  }

  AppException _mapDioException(DioException e, {required String fallback}) {
    if (e.response?.statusCode == 404) {
      return const NotFoundException('Not found');
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return NetworkException(e.message ?? 'Network error occurred');
    }
    final responseData = e.response?.data;
    final message = responseData is Map<String, dynamic>
        ? responseData['message'] as String?
        : null;
    return ServerException(
      message ?? e.message ?? fallback,
      statusCode: e.response?.statusCode,
    );
  }
}
