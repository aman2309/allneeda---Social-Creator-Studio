import '../../domain/entities/order.dart';
import 'cart_item_model.dart';

/// Order data model
class OrderModel extends Order {
  const OrderModel({
    required super.id,
    required super.products,
    required super.serviceId,
    required super.userId,
    required super.orderType,
    required super.paymentMethodId,
    required super.orderStatus,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
    required super.orderNowId,
    super.applyDiscountId,
    super.deliveryAddressId,
    super.transactionId,
    super.service,
    super.user,
    super.paymentMethod,
    super.deliveryAddress,
    super.transaction,
    super.discount,
    super.createdBy,
    super.updatedBy,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    try {
      final products = (json['Product'] as List<dynamic>?)
              ?.map((item) => CartItemModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [];

      // Parse service_id
      String serviceId;
      OrderService? service;
      if (json['service_id'] is String) {
        serviceId = json['service_id'] as String;
      } else if (json['service_id'] is Map<String, dynamic>) {
        final serviceData = json['service_id'] as Map<String, dynamic>;
        serviceId = serviceData['_id'] as String;
        service = OrderServiceModel.fromJson(serviceData);
      } else {
        serviceId = '';
      }

    // Parse User_Id
    String userId;
    OrderUser? user;
    if (json['User_Id'] is String) {
      userId = json['User_Id'] as String;
    } else if (json['User_Id'] is Map<String, dynamic>) {
      final userData = json['User_Id'] as Map<String, dynamic>;
      userId = userData['_id'] as String;
      user = OrderUserModel.fromJson(userData);
    } else {
      userId = '';
    }

    // Parse payment_method_id
    String paymentMethodId;
    PaymentMethod? paymentMethod;
    if (json['payment_method_id'] is String) {
      paymentMethodId = json['payment_method_id'] as String;
    } else if (json['payment_method_id'] is Map<String, dynamic>) {
      final paymentData = json['payment_method_id'] as Map<String, dynamic>;
      paymentMethodId = paymentData['_id'] as String;
      paymentMethod = PaymentMethodModel.fromJson(paymentData);
    } else {
      paymentMethodId = '';
    }

      return OrderModel(
        id: json['_id'] as String,
        products: products,
        serviceId: serviceId,
        userId: userId,
        orderType: json['Order'] as String? ?? 'Delivery',
        paymentMethodId: paymentMethodId,
        orderStatus: json['OrderStatus'] as String? ?? 'Pending',
        status: json['Status'] as bool? ?? true,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now(),
        updatedAt: json['updated_at'] != null
            ? DateTime.parse(json['updated_at'] as String)
            : DateTime.now(),
        orderNowId: json['Order_Now_id'] as int? ?? 0,
        applyDiscountId: json['applyDiscount_id'] is Map<String, dynamic>
            ? (json['applyDiscount_id'] as Map<String, dynamic>)['_id'] as String?
            : json['applyDiscount_id'] as String?,
        deliveryAddressId: json['Delivery_address_id'] is Map<String, dynamic>
            ? (json['Delivery_address_id'] as Map<String, dynamic>)['_id'] as String?
            : json['Delivery_address_id'] as String?,
        transactionId: json['Trangection_Id'] is Map<String, dynamic>
            ? (json['Trangection_Id'] as Map<String, dynamic>)['_id'] as String?
            : json['Trangection_Id'] as String?,
        service: service,
        user: user,
        paymentMethod: paymentMethod,
        deliveryAddress: json['Delivery_address_id'] is Map<String, dynamic>
            ? DeliveryAddressModel.fromJson(json['Delivery_address_id'] as Map<String, dynamic>)
            : null,
        transaction: json['Trangection_Id'] is Map<String, dynamic>
            ? TransactionModel.fromJson(json['Trangection_Id'] as Map<String, dynamic>)
            : null,
        discount: json['applyDiscount_id'] is Map<String, dynamic>
            ? DiscountModel.fromJson(json['applyDiscount_id'] as Map<String, dynamic>)
            : null,
        createdBy: json['created_by'] is Map<String, dynamic>
            ? OrderUserModel.fromJson(json['created_by'] as Map<String, dynamic>)
            : null,
        updatedBy: json['updated_by'] is Map<String, dynamic>
            ? OrderUserModel.fromJson(json['updated_by'] as Map<String, dynamic>)
            : null,
      );
    } catch (e, stackTrace) {
      // Log the error with details
      print('❌ Error parsing OrderModel:');
      print('   Error: $e');
      print('   OrderId: ${json['_id']}');
      print('   Order_Now_id: ${json['Order_Now_id']}');
      print('   StackTrace: $stackTrace');
      rethrow;
    }
  }
}

/// Order service model
class OrderServiceModel extends OrderService {
  const OrderServiceModel({
    required super.id,
    required super.name,
    required super.serviceId,
    super.description,
    super.emozji,
    super.status,
  });

  factory OrderServiceModel.fromJson(Map<String, dynamic> json) {
    return OrderServiceModel(
      id: json['_id'] as String,
      name: json['name'] as String,
      serviceId: json['service_id'] as int,
      description: json['description'] as String?,
      emozji: json['emozji'] as String?,
      status: json['status'] as bool?,
    );
  }
}

/// Order user model
class OrderUserModel extends OrderUser {
  const OrderUserModel({
    required super.id,
    required super.phoneNo,
    required super.userId,
    super.firstName,
    super.lastName,
    super.email,
    super.referralCode,
  });

  factory OrderUserModel.fromJson(Map<String, dynamic> json) {
    return OrderUserModel(
      id: json['_id'] as String,
      phoneNo: json['phoneNo'] as String,
      userId: json['user_id'] as int,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      email: json['Email'] as String?,
      referralCode: json['ReferralCode'] as String?,
    );
  }
}

/// Payment method model
class PaymentMethodModel extends PaymentMethod {
  const PaymentMethodModel({
    required super.id,
    required super.paymentMethod,
    required super.paymentMethodId,
    super.emoji,
    super.status,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: json['_id'] as String,
      paymentMethod: json['payment_method'] as String,
      paymentMethodId: json['payment_method_id'] as int,
      emoji: json['emoji'] as String?,
      status: json['Status'] as bool?,
    );
  }
}

/// Delivery address model
class DeliveryAddressModel extends DeliveryAddress {
  const DeliveryAddressModel({
    required super.id,
    required super.address,
    required super.userAddressId,
    super.googleAddress,
    super.city,
    super.state,
    super.country,
    super.zipcode,
    super.setDefault,
  });

  factory DeliveryAddressModel.fromJson(Map<String, dynamic> json) {
    return DeliveryAddressModel(
      id: json['_id'] as String,
      address: json['Address'] as String,
      userAddressId: json['User_Address_id'] as int,
      googleAddress: json['GoogleAddress'] as String?,
      city: json['City'] as int?,
      state: json['State'] as int?,
      country: json['Country'] as int?,
      zipcode: json['zipcode'] as String?,
      setDefault: json['setDefult'] as bool?, // Note: API has typo "setDefult"
    );
  }
}

/// Transaction model
class TransactionModel extends Transaction {
  const TransactionModel({
    required super.id,
    required super.amount,
    required super.status,
    required super.transactionId,
    super.referenceNumber,
    super.transactionType,
    super.transactionDate,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] as String,
      transactionId: json['transaction_id'] as int,
      referenceNumber: json['reference_number'] as String?,
      transactionType: json['transactionType'] as String?,
      transactionDate: json['transaction_date'] != null
          ? DateTime.parse(json['transaction_date'] as String)
          : null,
    );
  }
}

/// Discount model
class DiscountModel extends Discount {
  const DiscountModel({
    required super.id,
    required super.name,
    required super.code,
    required super.discountId,
    super.pricefix,
    super.pricePresentes,
    super.description,
  });

  factory DiscountModel.fromJson(Map<String, dynamic> json) {
    return DiscountModel(
      id: json['_id'] as String,
      name: json['name'] as String,
      code: json['code'] as String,
      discountId: json['Discounts_id'] as int,
      pricefix: (json['pricefix'] as num?)?.toDouble(),
      pricePresentes: (json['pricePresentes'] as num?)?.toDouble(),
      description: json['Description'] as String?,
    );
  }
}

/// Order pagination model
class OrderPaginationModel extends OrderPagination {
  const OrderPaginationModel({
    required super.currentPage,
    required super.totalPages,
    required super.totalItems,
    required super.itemsPerPage,
    super.hasNextPage,
    super.hasPrevPage,
  });

  factory OrderPaginationModel.fromJson(Map<String, dynamic> json) {
    return OrderPaginationModel(
      currentPage: json['currentPage'] as int,
      totalPages: json['totalPages'] as int,
      totalItems: json['totalItems'] as int,
      itemsPerPage: json['itemsPerPage'] as int,
      hasNextPage: json['hasNextPage'] as bool? ?? false,
      hasPrevPage: json['hasPrevPage'] as bool? ?? false,
    );
  }
}

/// Order response model wrapping the API response
class OrderResponseModel {
  const OrderResponseModel({
    required this.success,
    required this.message,
    required this.data,
    this.pagination,
  });

  final bool success;
  final String message;
  final List<OrderModel> data;
  final OrderPaginationModel? pagination;

  factory OrderResponseModel.fromJson(Map<String, dynamic> json) {
    final data = <OrderModel>[];
    final rawData = json['data'] as List<dynamic>?;

    if (rawData != null) {
      for (final item in rawData) {
        try {
          final order = OrderModel.fromJson(item as Map<String, dynamic>);
          data.add(order);
        } catch (e) {
          // Log the error but continue processing other orders
          print('⚠️  Skipping order due to parsing error: $e');
          print('   Order data: $item');
        }
      }
    }

    return OrderResponseModel(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: data,
      pagination: json['pagination'] != null
          ? OrderPaginationModel.fromJson(json['pagination'] as Map<String, dynamic>)
          : null,
    );
  }
}
