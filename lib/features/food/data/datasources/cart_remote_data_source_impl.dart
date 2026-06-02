import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/cart_item_model.dart';
import '../models/cart_model.dart';
import 'cart_remote_data_source.dart';

/// Cart remote data source implementation
class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  CartRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<CartResponseModel> getCartItems({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getCart,
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return CartResponseModel.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to get cart items',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Cart endpoint not found');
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
  Future<CartModel> addToCart({
    required List<CartItemModel> products,
    required String serviceId,
    bool status = true,
    String? orderType,
    String? cartType,
  }) async {
    try {
      // Determine if this is a shopping deal cart based on cartType
      final isShoppingDeal = cartType == 'ShopingDeal';
      
      final requestBody = <String, dynamic>{
        'Product': products.map((item) => item.toJson(isShoppingDeal: isShoppingDeal)).toList(),
        'service_id': serviceId,
        'Status': status,
      };
      
      // Add optional fields if provided
      if (orderType != null) {
        requestBody['orderType'] = orderType;
      }
      if (cartType != null) {
        requestBody['cartType'] = cartType;
      }

      // Debug logging
      print('📦 Cart Request Body:');
      print(requestBody);
      print('📦 Products JSON:');
      products.forEach((p) => print(p.toJson()));

      final response = await _dioClient.post(
        ApiEndpoints.createCart,
        data: requestBody,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          if (data['success'] == true) {
            return CartModel.fromJson(data['data'] as Map<String, dynamic>);
          } else {
            // If response doesn't have success field, try parsing directly
            return CartModel.fromJson(data);
          }
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to add items to cart',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      // Enhanced error logging
      print('❌ Cart API Error:');
      print('Status Code: ${e.response?.statusCode}');
      print('Response Data: ${e.response?.data}');
      print('Request Data: ${e.requestOptions.data}');

      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Cart endpoint not found');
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
  Future<CartModel> updateCart({
    required int cartId,
    required List<CartItemModel> products,
    required String serviceId,
    bool status = true,
    String? orderType,
    String? cartType,
    int? applyDiscountId,
  }) async {
    try {
      final requestBody = <String, dynamic>{
        'Product': products.map((item) => item.toJson()).toList(),
        'service_id': serviceId,
        'Status': status,
      };

      // Add optional fields if provided
      if (orderType != null) {
        requestBody['orderType'] = orderType;
      }
      if (cartType != null) {
        requestBody['cartType'] = cartType;
      }
      if (applyDiscountId != null) {
        requestBody['applyDiscount_id'] = applyDiscountId;
      }

      // Debug logging
      print('📦 Update Cart Request Body:');
      print(requestBody);

      final response = await _dioClient.put(
        ApiEndpoints.updateCart(cartId),
        data: requestBody,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          if (data['success'] == true) {
            return CartModel.fromJson(data['data'] as Map<String, dynamic>);
          } else {
            return CartModel.fromJson(data);
          }
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to update cart',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      // Enhanced error logging
      print('❌ Update Cart API Error:');
      print('Status Code: ${e.response?.statusCode}');
      print('Response Data: ${e.response?.data}');

      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Cart not found');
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
  Future<void> deleteCart(int cartId) async {
    try {
      final response = await _dioClient.delete(
        ApiEndpoints.deleteCart(cartId),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException(
          'Failed to delete cart',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Cart not found');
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

