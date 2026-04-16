import '../../domain/entities/cart.dart';
import 'cart_item_model.dart';

/// Cart data model
class CartModel extends Cart {
  const CartModel({
    required super.products,
    required super.serviceId,
    super.status,
    super.id,
    super.service,
    super.user,
    super.createdAt,
    super.updatedAt,
    super.cartId,
    super.orderType,
    super.cartType,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final products = (json['Product'] as List<dynamic>?)
            ?.map((item) => CartItemModel.fromJson(item as Map<String, dynamic>))
            .toList() ??
        [];

    // Parse service_id - it can be either a String or an object
    String serviceId;
    Service? service;
    if (json['service_id'] is String) {
      serviceId = json['service_id'] as String;
    } else if (json['service_id'] is Map<String, dynamic>) {
      final serviceData = json['service_id'] as Map<String, dynamic>;
      serviceId = serviceData['_id'] as String;
      service = ServiceModel.fromJson(serviceData);
    } else {
      serviceId = '';
    }

    // Parse User_Id - it can be either a String (ID) or an object
    User? user;
    if (json['User_Id'] != null) {
      if (json['User_Id'] is Map<String, dynamic>) {
        user = UserModel.fromJson(json['User_Id'] as Map<String, dynamic>);
      } else if (json['User_Id'] is String) {
        // If it's just a string ID, create a minimal User object
        user = UserModel(
          id: json['User_Id'] as String,
          firstName: null,
          lastName: null,
          phoneNo: null,
          userId: null,
        );
      }
    }

    return CartModel(
      products: products,
      serviceId: serviceId,
      status: json['Status'] as bool? ?? true,
      id: json['_id'] as String?,
      service: service,
      user: user,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      cartId: json['Cart_id'] as int?,
      orderType: json['orderType'] as String?,
      cartType: json['cartType'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Product': products
          .map((item) => (item as CartItemModel).toJson())
          .toList(),
      'service_id': serviceId,
      'Status': status,
    };
  }
}

/// Service model
class ServiceModel extends Service {
  const ServiceModel({
    required super.id,
    required super.name,
    super.description,
    super.emozji,
    super.status,
    super.serviceId,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      emozji: json['emozji'] as String?,
      status: json['status'] as bool?,
      serviceId: json['service_id'] as int?,
    );
  }
}

/// User model
class UserModel extends User {
  const UserModel({
    required super.id,
    super.firstName,
    super.lastName,
    super.phoneNo,
    super.userId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] as String,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      phoneNo: json['phoneNo'] as String?,
      userId: json['user_id'] as int?,
    );
  }
}

/// Pagination model
class PaginationModel extends Pagination {
  const PaginationModel({
    required super.currentPage,
    required super.totalPages,
    required super.totalItems,
    required super.itemsPerPage,
    super.hasNextPage,
    super.hasPrevPage,
  });

  factory PaginationModel.fromJson(Map<String, dynamic> json) {
    return PaginationModel(
      currentPage: json['currentPage'] as int,
      totalPages: json['totalPages'] as int,
      totalItems: json['totalItems'] as int,
      itemsPerPage: json['itemsPerPage'] as int,
      hasNextPage: json['hasNextPage'] as bool? ?? false,
      hasPrevPage: json['hasPrevPage'] as bool? ?? false,
    );
  }
}

/// Cart response model wrapping the API response
class CartResponseModel {
  const CartResponseModel({
    required this.success,
    required this.message,
    required this.data,
    this.pagination,
  });

  final bool success;
  final String message;
  final List<CartModel> data;
  final PaginationModel? pagination;

  factory CartResponseModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as List<dynamic>?)
            ?.map((item) => CartModel.fromJson(item as Map<String, dynamic>))
            .toList() ??
        [];

    return CartResponseModel(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: data,
      pagination: json['pagination'] != null
          ? PaginationModel.fromJson(json['pagination'] as Map<String, dynamic>)
          : null,
    );
  }
}

