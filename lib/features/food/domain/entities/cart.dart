import 'cart_item.dart';

/// Cart entity representing a shopping cart
class Cart {
  const Cart({
    required this.products,
    required this.serviceId,
    this.status = true,
    this.id,
    this.service,
    this.user,
    this.createdAt,
    this.updatedAt,
    this.cartId,
    this.orderType,
    this.cartType,
  });

  final List<CartItem> products;
  final String serviceId;
  final bool status;
  final String? id;
  final Service? service;
  final User? user;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? cartId;
  final String? orderType; // "Normal", "Express", etc.
  final String? cartType; // "Restaurant", "Grocery", etc.
}

/// Service entity
class Service {
  const Service({
    required this.id,
    required this.name,
    this.description,
    this.emozji,
    this.status,
    this.serviceId,
  });

  final String id;
  final String name;
  final String? description;
  final String? emozji;
  final bool? status;
  final int? serviceId;
}

/// User entity
class User {
  const User({
    required this.id,
    this.firstName,
    this.lastName,
    this.phoneNo,
    this.userId,
  });

  final String id;
  final String? firstName;
  final String? lastName;
  final String? phoneNo;
  final int? userId;
}

/// Pagination entity
class Pagination {
  const Pagination({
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

