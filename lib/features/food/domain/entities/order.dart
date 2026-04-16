import 'cart_item.dart';

/// Order entity representing a customer order
class Order {
  const Order({
    required this.id,
    required this.products,
    required this.serviceId,
    required this.userId,
    required this.orderType,
    required this.paymentMethodId,
    required this.orderStatus,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.orderNowId,
    this.applyDiscountId,
    this.deliveryAddressId,
    this.transactionId,
    this.service,
    this.user,
    this.paymentMethod,
    this.deliveryAddress,
    this.transaction,
    this.discount,
    this.createdBy,
    this.updatedBy,
  });

  final String id;
  final List<CartItem> products;
  final String serviceId;
  final String userId;
  final String orderType; // "Delivery" or "Pickup"
  final String paymentMethodId;
  final String orderStatus; // "Pending", "Completed", etc.
  final bool status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int orderNowId;
  final String? applyDiscountId;
  final String? deliveryAddressId;
  final String? transactionId;
  final OrderService? service;
  final OrderUser? user;
  final PaymentMethod? paymentMethod;
  final DeliveryAddress? deliveryAddress;
  final Transaction? transaction;
  final Discount? discount;
  final OrderUser? createdBy;
  final OrderUser? updatedBy;

  /// Calculate total price for all items in the order
  double get totalPrice {
    return products.fold<double>(0.0, (sum, item) {
      final itemTotal = (item.price - item.discountPrice) * item.quantity;
      return sum + itemTotal;
    });
  }

  /// Calculate total quantity of all items
  int get totalQuantity {
    return products.fold<int>(0, (sum, item) => sum + item.quantity);
  }
}

/// Order service entity
class OrderService {
  const OrderService({
    required this.id,
    required this.name,
    required this.serviceId,
    this.description,
    this.emozji,
    this.status,
  });

  final String id;
  final String name;
  final int serviceId;
  final String? description;
  final String? emozji;
  final bool? status;
}

/// Order user entity
class OrderUser {
  const OrderUser({
    required this.id,
    required this.phoneNo,
    required this.userId,
    this.firstName,
    this.lastName,
    this.email,
    this.referralCode,
  });

  final String id;
  final String phoneNo;
  final int userId;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? referralCode;
}

/// Payment method entity
class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.paymentMethod,
    required this.paymentMethodId,
    this.emoji,
    this.status,
  });

  final String id;
  final String paymentMethod;
  final int paymentMethodId;
  final String? emoji;
  final bool? status;
}

/// Delivery address entity
class DeliveryAddress {
  const DeliveryAddress({
    required this.id,
    required this.address,
    required this.userAddressId,
    this.googleAddress,
    this.city,
    this.state,
    this.country,
    this.zipcode,
    this.setDefault,
  });

  final String id;
  final String address;
  final int userAddressId;
  final String? googleAddress;
  final int? city;
  final int? state;
  final int? country;
  final String? zipcode;
  final bool? setDefault;
}

/// Transaction entity
class Transaction {
  const Transaction({
    required this.id,
    required this.amount,
    required this.status,
    required this.transactionId,
    this.referenceNumber,
    this.transactionType,
    this.transactionDate,
  });

  final String id;
  final double amount;
  final String status;
  final int transactionId;
  final String? referenceNumber;
  final String? transactionType;
  final DateTime? transactionDate;
}

/// Discount entity
class Discount {
  const Discount({
    required this.id,
    required this.name,
    required this.code,
    required this.discountId,
    this.pricefix,
    this.pricePresentes,
    this.description,
  });

  final String id;
  final String name;
  final String code;
  final int discountId;
  final double? pricefix;
  final double? pricePresentes;
  final String? description;
}

/// Pagination entity for orders
class OrderPagination {
  const OrderPagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
    this.hasNextPage = false,
    this.hasPrevPage = false,
  });

  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final bool hasNextPage;
  final bool hasPrevPage;
}
