import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/features/stripe_payment_social/data/stripe_models/stripe_payment_intent_model.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities_stripe/stripe_payment_intent.dart';
import 'stripe_payment_remote_data_source.dart';

/// Stripe payment remote data source implementation
class StripePaymentRemoteDataSourceImpl
    implements StripePaymentRemoteDataSource {
  StripePaymentRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<StripePaymentIntentResponse> createPaymentIntent({
    required double amount,
    required String currency,
    required String customerEmail,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final requestBody = <String, dynamic>{
        'amount': amount,
        'currency': currency.toUpperCase(),
        'customerEmail': customerEmail,
        if (metadata != null) 'metadata': metadata,
      };

      if (kDebugMode) {
        debugPrint('💳 Creating Stripe Payment Intent:');
        debugPrint('   Amount: $amount');
        debugPrint('   Currency: $currency');
        debugPrint('   Customer Email: $customerEmail');
        debugPrint('   Metadata: $metadata');
      }

      final response = await _dioClient.post(
        ApiEndpoints.createStripePaymentIntent,
        data: requestBody,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return StripePaymentIntentResponseModel.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to create payment intent',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException(
          'Create payment intent endpoint not found',
        );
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
      throw ServerException('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<StripeConfirmPaymentIntentResponse> confirmPaymentIntent({
    required String paymentIntentId,
    required String paymentMethodId,
  }) async {
    try {
      final requestBody = {
        'paymentIntentId': paymentIntentId,
        'paymentMethodId': paymentMethodId,
      };

      if (kDebugMode) {
        debugPrint('💳 Confirming Stripe Payment Intent:');
        debugPrint('   Payment Intent ID: $paymentIntentId');
        debugPrint('   Payment Method ID: $paymentMethodId');
      }

      final response = await _dioClient.post(
        ApiEndpoints.confirmStripePaymentIntent,
        data: requestBody,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return StripeConfirmPaymentIntentResponseModel.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to confirm payment intent',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException(
          'Confirm payment intent endpoint not found',
        );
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
      throw ServerException('Unexpected error: ${e.toString()}');
    }
  }
}

