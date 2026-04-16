import '../../domain/entities/cart_item.dart';

/// Cart item data model
class CartItemModel extends CartItem {
  const CartItemModel({
    required super.itemId,
    required super.size,
    required super.quantity,
    required super.price,
    super.discountPrice,
    super.itemDetails,
    super.isGroceryItem,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    try {
      // Handle Item_id (restaurant), groceryItem_id (grocery), and shoppingDealsItem_id (shopping deals)
      String itemId;
      bool isGroceryItem = false;

      if (json['shoppingDealsItem_id'] != null) {
        // Shopping deals item
        final itemIdValue = json['shoppingDealsItem_id'];
        itemId = itemIdValue is int ? itemIdValue.toString() : itemIdValue.toString();
      } else if (json['groceryItem_id'] != null) {
        // Grocery item
        final itemIdValue = json['groceryItem_id'];
        itemId = itemIdValue is int ? itemIdValue.toString() : itemIdValue.toString();
        isGroceryItem = true;
      } else if (json['Item_id'] != null) {
        // Restaurant item
        final itemIdValue = json['Item_id'];
        itemId = itemIdValue is int ? itemIdValue.toString() : itemIdValue.toString();
      } else {
        // If all are null, use a default placeholder or extract from ItemDetails
        if (json['ItemDetails'] != null && json['ItemDetails']['_id'] != null) {
          itemId = json['ItemDetails']['_id'].toString();
        } else {
          // Use a placeholder ID when no ID is available
          itemId = 'unknown_${DateTime.now().millisecondsSinceEpoch}';
        }
      }

      return CartItemModel(
        itemId: itemId,
        size: json['Size'] as int,
        quantity: json['Quantity'] as int,
        price: (json['Price'] as num).toDouble(),
        discountPrice: (json['DiscountPrice'] as num?)?.toDouble() ?? 0.0,
        itemDetails: json['ItemDetails'] != null
            ? ItemDetailsModel.fromJson(json['ItemDetails'] as Map<String, dynamic>)
            : null,
        isGroceryItem: isGroceryItem,
      );
    } catch (e, stackTrace) {
      print('❌ Error parsing CartItemModel:');
      print('   Error: $e');
      print('   Item_id: ${json['Item_id']}');
      print('   groceryItem_id: ${json['groceryItem_id']}');
      print('   shoppingDealsItem_id: ${json['shoppingDealsItem_id']}');
      print('   Full JSON: $json');
      print('   StackTrace: $stackTrace');
      rethrow;
    }
  }

  Map<String, dynamic> toJson({bool isShoppingDeal = false}) {
    // Use shoppingDealsItem_id for shopping deals, groceryItem_id for grocery items, Item_id for restaurant items
    final Map<String, dynamic> json = {
      'Size': size,
      'Quantity': quantity,
      'Price': price,
      'DiscountPrice': discountPrice,
    };
    
    if (isShoppingDeal) {
      json['shoppingDealsItem_id'] = itemId; // String (MongoDB ObjectId)
    } else if (isGroceryItem) {
      json['groceryItem_id'] = itemId; // String (MongoDB ObjectId)
    } else {
      json['Item_id'] = itemId; // String (MongoDB ObjectId)
    }
    
    return json;
  }
}

/// Item details model
class ItemDetailsModel extends ItemDetails {
  const ItemDetailsModel({
    required super.id,
    required super.name,
    super.description,
    super.itemImage,
    super.rating,
    super.deliveryTime,
    super.currentStock,
    super.unit,
    super.unitPrice,
    super.businessBranch,
    super.category,
  });

  factory ItemDetailsModel.fromJson(Map<String, dynamic> json) {
    // Handle business_Branch_id - can be either an object or an integer
    BusinessBranch? businessBranch;
    final businessBranchId = json['business_Branch_id'];
    if (businessBranchId != null) {
      if (businessBranchId is Map<String, dynamic>) {
        businessBranch = BusinessBranchModel.fromJson(businessBranchId);
      } else if (businessBranchId is int) {
        // If it's just an integer ID, create a minimal BusinessBranch object
        businessBranch = BusinessBranchModel(
          id: businessBranchId.toString(),
          firstName: null,
          lastName: null,
          email: null,
          address: null,
          emozi: null,
          branchImage: null,
        );
      }
    }

    // Handle category - can be Restaurant_item_Category_id (restaurant) or item_Category_id (shopping deals)
    ItemCategory? category;
    final restaurantCategoryId = json['Restaurant_item_Category_id'];
    final shoppingCategoryId = json['item_Category_id'];
    
    if (restaurantCategoryId != null) {
      // Restaurant item category
      if (restaurantCategoryId is Map<String, dynamic>) {
        category = ItemCategoryModel.fromJson(restaurantCategoryId);
      }
    } else if (shoppingCategoryId != null) {
      // Shopping deals item category
      if (shoppingCategoryId is Map<String, dynamic>) {
        category = ItemCategoryModel.fromJson(shoppingCategoryId);
      }
    }

    // Handle item image - can be item_image (restaurant/grocery) or item_image (shopping deals)
    final itemImage = json['item_image'] as String?;

    // Handle price - can be unitPrice (restaurant/grocery) or item_price (shopping deals)
    final unitPrice = (json['unitPrice'] as num?)?.toDouble() ?? 
                     (json['item_price'] as num?)?.toDouble();

    // Handle stock - can be CurrentStock (restaurant/grocery) or Stock_count (shopping deals)
    final currentStock = json['CurrentStock'] as int? ?? 
                        json['Stock_count'] as int?;

    return ItemDetailsModel(
      id: json['_id'] as String,
      name: json['name'] as String,
      description: json['Description'] as String?,
      itemImage: itemImage,
      rating: (json['rating'] as num?)?.toDouble(),
      deliveryTime: json['DeliveryTime'] as String?,
      currentStock: currentStock,
      unit: json['unit'] as String?,
      unitPrice: unitPrice,
      businessBranch: businessBranch,
      category: category,
    );
  }
}

/// Business branch model
class BusinessBranchModel extends BusinessBranch {
  const BusinessBranchModel({
    required super.id,
    super.firstName,
    super.lastName,
    super.email,
    super.address,
    super.emozi,
    super.branchImage,
  });

  factory BusinessBranchModel.fromJson(Map<String, dynamic> json) {
    return BusinessBranchModel(
      id: json['_id'] as String,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      email: json['Email'] as String?,
      address: json['Address'] as String?,
      emozi: json['emozi'] as String?,
      branchImage: json['BranchImage'] as String?,
    );
  }
}

/// Item category model
class ItemCategoryModel extends ItemCategory {
  const ItemCategoryModel({
    required super.id,
    required super.categoryName,
    super.description,
  });

  factory ItemCategoryModel.fromJson(Map<String, dynamic> json) {
    return ItemCategoryModel(
      id: json['_id'] as String,
      categoryName: json['CategoryName'] as String,
      description: json['Description'] as String?,
    );
  }
}

