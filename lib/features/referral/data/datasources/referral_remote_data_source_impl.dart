import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/referral_models.dart';
import 'referral_remote_data_source.dart';

class ReferralRemoteDataSourceImpl implements ReferralRemoteDataSource {
  ReferralRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  Map<String, dynamic> _parseDataMap(Response<dynamic> response) {
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const ServerException('Invalid referral response format');
    }
    if (data['success'] != true) {
      throw ServerException(
        data['message'] as String? ?? 'Referral request failed',
        statusCode: response.statusCode,
      );
    }
    final payload = data['data'];
    if (payload is! Map<String, dynamic>) {
      throw const ServerException('Invalid referral data payload');
    }
    return payload;
  }

  @override
  Future<ReferralScreenDataModel> getReferralScreen({
    int frequentLimit = 4,
    int allLimit = 20,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.referralScreen,
        queryParameters: <String, dynamic>{
          'frequentLimit': frequentLimit,
          'allLimit': allLimit,
        },
      );

      if (response.statusCode == 200) {
        return ReferralScreenDataModel.fromJson(_parseDataMap(response));
      }

      throw ServerException(
        'Failed to fetch referral screen',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Referral screen not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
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
      if (e is ServerException ||
          e is NotFoundException ||
          e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<ReferralCodeDetailsModel> getReferralCode(String code) async {
    try {
      final response = await _dioClient.get(ApiEndpoints.referralCode(code));

      if (response.statusCode == 200) {
        return ReferralCodeDetailsModel.fromJson(_parseDataMap(response));
      }

      throw ServerException(
        'Failed to fetch referral code',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Referral code not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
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
      if (e is ServerException ||
          e is NotFoundException ||
          e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<ReferralApplyResultModel> applyReferralCode(
    String referralCode,
  ) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.referralApplyCode,
        data: <String, dynamic>{'referralCode': referralCode},
      );

      if (response.statusCode == 200) {
        return ReferralApplyResultModel.fromJson(_parseDataMap(response));
      }

      throw ServerException(
        'Failed to apply referral code',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Referral code not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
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
      if (e is ServerException ||
          e is NotFoundException ||
          e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<ReferralSendInviteResultModel> sendReferralInvite({
    required List<int> recipientUserIds,
    String? message,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.referralSendInvite,
        data: <String, dynamic>{
          'recipientUserIds': recipientUserIds,
          if (message != null && message.isNotEmpty) 'message': message,
        },
      );

      if (response.statusCode == 200) {
        return ReferralSendInviteResultModel.fromJson(_parseDataMap(response));
      }

      throw ServerException(
        'Failed to send referral invite',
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
      if (e is ServerException ||
          e is NotFoundException ||
          e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }
}
