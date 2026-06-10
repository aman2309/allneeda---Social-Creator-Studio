import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/influencer_application_model.dart';
import 'influencer_remote_data_source.dart';

// class InfluencerRemoteDataSourceImpl implements InfluencerRemoteDataSource {
//   InfluencerRemoteDataSourceImpl(this._dioClient);
//
//   final DioClient _dioClient;
//
//   @override
//   Future<InfluencerApplicationResponseModel> createInfluencer(
//     InfluencerApplicationModel application,
//   ) async {
//     try {
//       final response = await _dioClient.post(
//         ApiEndpoints.createInfluencer,
//         data: application.toJson(),
//       );
//
//       if (response.statusCode == 200 || response.statusCode == 201) {
//         final data = response.data;
//
//         if (data is Map<String, dynamic>) {
//           return InfluencerApplicationResponseModel.fromJson(data);
//         }
//
//         throw const ServerException('Invalid response format');
//       } else {
//         throw ServerException(
//           'Failed to create influencer application',
//           statusCode: response.statusCode,
//         );
//       }
//     } on DioException catch (e) {
//       if (e.type == DioExceptionType.connectionTimeout ||
//           e.type == DioExceptionType.sendTimeout ||
//           e.type == DioExceptionType.receiveTimeout ||
//           e.type == DioExceptionType.connectionError) {
//         throw NetworkException(e.message ?? 'Network error occurred');
//       } else {
//         throw ServerException(
//           e.response?.data?['message'] as String? ??
//               e.message ??
//               'Server error occurred',
//           statusCode: e.response?.statusCode,
//         );
//       }
//     } catch (e) {
//       if (e is ServerException || e is NetworkException) {
//         rethrow;
//       }
//       throw ServerException(e.toString());
//     }
//   }
// }

import 'package:flutter/foundation.dart';

class InfluencerRemoteDataSourceImpl implements InfluencerRemoteDataSource {
  InfluencerRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<InfluencerApplicationResponseModel> createInfluencer(
      InfluencerApplicationModel application,
      ) async {
    try {
      /// -------- REQUEST DEBUG --------
      debugPrint('🚀 [Influencer API] Sending create influencer request');
      debugPrint('📤 Endpoint: ${ApiEndpoints.createInfluencer}');
      debugPrint('📤 Payload: ${application.toJson()}');

      final response = await _dioClient.post(
        ApiEndpoints.createInfluencer,
        data: application.toJson(),
      );

      /// -------- RESPONSE DEBUG --------
      debugPrint('📥 [Influencer API] Status Code: ${response.statusCode}');
      debugPrint('📥 [Influencer API] Response Data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        if (data is Map<String, dynamic>) {
          debugPrint('✅ [Influencer API] Response parsed successfully');

          return InfluencerApplicationResponseModel.fromJson(data);
        }

        debugPrint('❌ [Influencer API] Invalid response format');

        throw const ServerException('Invalid response format');
      } else {
        debugPrint(
          '❌ [Influencer API] Unexpected status code: ${response.statusCode}',
        );

        throw ServerException(
          'Failed to create influencer application',
          statusCode: response.statusCode,
        );
      }
    }

    /// -------- DIO EXCEPTION HANDLING --------
    on DioException catch (e) {
      debugPrint('❌ [Influencer API] DioException occurred');
      debugPrint('📛 Type: ${e.type}');
      debugPrint('📛 Message: ${e.message}');
      debugPrint('📛 Response: ${e.response?.data}');
      debugPrint('📛 Status Code: ${e.response?.statusCode}');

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
    }

    /// -------- GENERIC ERROR HANDLING --------
    catch (e) {
      debugPrint('❌ [Influencer API] Unexpected error: $e');

      if (e is ServerException || e is NetworkException) {
        rethrow;
      }

      throw ServerException(e.toString());
    }
  }
}