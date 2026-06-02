import 'package:dio/dio.dart';

import '../network/api_client.dart';
import '../network/api_endpoints.dart';

/// Service for handling ID verification API calls
class IdVerificationService {
  IdVerificationService._();

  static final IdVerificationService instance = IdVerificationService._();

  /// Submit ID verification data
  ///
  /// Parameters:
  /// - [name]: Name on the ID
  /// - [frontImage]: Base64 encoded front image or image URL
  /// - [backImage]: Base64 encoded back image or image URL
  /// - [pic]: Base64 encoded selfie or image URL
  Future<Map<String, dynamic>> submitIdVerification({
    required String name,
    required String frontImage,
    required String backImage,
    required String pic,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        ApiEndpoints.addIdVerification,
        data: {
          'name': name,
          'frontImage': frontImage,
          'backImage': backImage,
          'pic': pic,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': 'ID verification submitted successfully',
          'data': response.data,
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to submit ID verification',
          'statusCode': response.statusCode,
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data?['message'] ??
                   e.message ??
                   'Network error occurred',
        'statusCode': e.response?.statusCode,
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
}
