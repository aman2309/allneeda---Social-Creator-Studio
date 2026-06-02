/// Cart item entity representing a product in the cart
class CartItem {
  const CartItem({
    required this.itemId,
    required this.size,
    required this.quantity,
    required this.price,
    this.discountPrice = 0.0,
    this.itemDetails,
    this.isGroceryItem = false,
  });

  final String itemId;
  final int size;
  final int quantity;
  final double price;
  final double discountPrice;
  final ItemDetails? itemDetails;
  final bool isGroceryItem; // true for grocery items, false for restaurant items
}

/// Item details entity
class ItemDetails {
  const ItemDetails({
    required this.id,
    required this.name,
    this.description,
    this.itemImage,
    this.rating,
    this.deliveryTime,
    this.currentStock,
    this.unit,
    this.unitPrice,
    this.businessBranch,
    this.category,
  });

  final String id;
  final String name;
  final String? description;
  final String? itemImage;
  final double? rating;
  final String? deliveryTime;
  final int? currentStock;
  final String? unit;
  final double? unitPrice;
  final BusinessBranch? businessBranch;
  final ItemCategory? category;
}

/// Business branch entity
class BusinessBranch {
  const BusinessBranch({
    required this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.address,
    this.emozi,
    this.branchImage,
  });

  final String id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? address;
  final String? emozi;
  final String? branchImage;
}

/// Item category entity
class ItemCategory {
  const ItemCategory({
    required this.id,
    required this.categoryName,
    this.description,
  });

  final String id;
  final String categoryName;
  final String? description;
}

