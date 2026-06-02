import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/cart_item.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import 'order_remote_data_source.dart';

/// Order remote data source implementation
class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  OrderRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<OrderResponseModel> getOrdersByAuth({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getOrdersByAuth,
        queryParameters: {'page': page, 'limit': limit},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return OrderResponseModel.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to get orders',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Orders endpoint not found');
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
  Future<OrderResponseModel> getCompletedOrders({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getCompletedOrders,
        queryParameters: {'page': page, 'limit': limit},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return OrderResponseModel.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to get completed orders',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Completed orders endpoint not found');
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
  Future<OrderModel> getOrderById(int orderId) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getOrderById(orderId),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          // Check if response has a 'data' field containing the order
          if (data.containsKey('data') && data['data'] is Map<String, dynamic>) {
            return OrderModel.fromJson(data['data'] as Map<String, dynamic>);
          }
          // Otherwise parse the response directly
          return OrderModel.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to get order by ID',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Order not found');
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
  Future<OrderModel> createOrder({
    required int paymentMethodId,
    required int deliveryAddressId,
    required String orderType,
    required List<CartItem> products,
    int? applyDiscountId,
    String orderTypeString = '',
    String cartType = 'Restaurant',
    int? transactionId,
  }) async {
    try {
      // Validate products list is not empty
      if (products.isEmpty) {
        throw const ServerException('Products list cannot be empty');
      }

      // Determine if this is a shopping deal order based on cartType
      final isShoppingDeal = cartType == 'ShopingDeal';
      
      // Convert CartItem entities to JSON format required by API
      final productList = products.map((item) {
        final itemModel = CartItemModel(
          itemId: item.itemId,
          size: item.size,
          quantity: item.quantity,
          price: item.price,
          discountPrice: item.discountPrice,
          itemDetails: item.itemDetails,
          isGroceryItem: item.isGroceryItem,
        );
        final json = itemModel.toJson(isShoppingDeal: isShoppingDeal);

        // API expects Item_id and groceryItem_id as strings (MongoDB ObjectIds)
        // Based on the logs, the API accepts MongoDB ObjectId strings, not integers
        // Keep Item_id and groceryItem_id as strings (no conversion needed)
        // The API will handle the MongoDB ObjectId format

        // Ensure Price and DiscountPrice are integers (API expects integers)
        json['Price'] = (json['Price'] as num).round();
        json['DiscountPrice'] = (json['DiscountPrice'] as num).round();

        return json;
      }).toList();

      // Ensure orderTypeString is "Catering" or "normal" (not empty)
      final finalOrderTypeString = orderTypeString.isEmpty
          ? 'normal'
          : orderTypeString;
      
      // Ensure cartType defaults to "Restaurant" if not provided
      final finalCartType = cartType.isEmpty ? 'Restaurant' : cartType;

      final requestBody = <String, dynamic>{
        'Product': productList,
        if (applyDiscountId != null) 'applyDiscount_id': applyDiscountId,
        'Order': orderType, // "Delivery" or "Picup"
        'payment_method_id': paymentMethodId,
        'paymentStatus': 'Pending',
        'Delivery_address_id': deliveryAddressId,
        if (transactionId != null) 'Trangection_Id': transactionId,
        'OrderStatus': 'Pending',
        'Status': true,
        'orderType': finalOrderTypeString, // "Catering" or "normal"
        'cartType': finalCartType, // "Restaurant" or "Grocery"
      };

      if (kDebugMode) {
        debugPrint('📦 Create Order Request Body:');
        debugPrint('   Products count: ${productList.length}');
        debugPrint('   Order: $orderType');
        debugPrint('   orderType: $finalOrderTypeString');
        debugPrint('   cartType: $finalCartType');
        debugPrint('   payment_method_id: $paymentMethodId');
        debugPrint('   Delivery_address_id: $deliveryAddressId');
        debugPrint('   applyDiscount_id: $applyDiscountId');
        debugPrint('   Product list: $productList');
      }

      final response = await _dioClient.post(
        ApiEndpoints.createOrder,
        data: requestBody,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          // Check if response has a 'data' field
          if (data.containsKey('data') &&
              data['data'] is Map<String, dynamic>) {
            return OrderModel.fromJson(data['data'] as Map<String, dynamic>);
          }
          // Otherwise parse the response directly
          return OrderModel.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to create order',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Create order endpoint not found');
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
  Future<Map<String, dynamic>> processPayment({
    required int orderId,
    required int paymentMethodId,
    required double amount,
    required String referenceNumber,
    String? metadata,
    String transactionType = 'Order_Now_Payment',
    String status = 'completed',
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.processPayment,
        data: {
          'order_id': orderId,
          'payment_method_id': paymentMethodId,
          'amount': amount,
          'reference_number': referenceNumber,
          if (metadata != null) 'metadata': metadata,
          'transactionType': transactionType,
          'status': status,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return data;
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to process payment',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Process payment endpoint not found');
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
