import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/food/widgets/add_to_cart_sheet.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';

class GroceryStoreDetailPage extends StatefulWidget {
  const GroceryStoreDetailPage({super.key, this.storeName});

  final String? storeName;

  @override
  State<GroceryStoreDetailPage> createState() => _GroceryStoreDetailPageState();
}

class _GroceryStoreDetailPageState extends State<GroceryStoreDetailPage> {
  int _selectedCategoryIndex = 0;

  @override
  Widget build(BuildContext context) {
    final categories = _groceryCategories;
    final selectedCategory = categories[_selectedCategoryIndex];
    final products = _getProductsForCategory(selectedCategory.id);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false, locationName: 'New York'),
            Padding(
              padding: EdgeInsets.fromLTRB(23.w, 10.h, 23.w, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    behavior: HitTestBehavior.opaque,
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 24.w,
                      color: AppColors.lightBlack,
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Text(
                    '7 - Eleven',
                    style: AppTypography.h3.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF303030),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10.h),
            SizedBox(
              height: 106.h,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 10.h),
                child: Row(
                  children: categories.asMap().entries.map((entry) {
                    final index = entry.key;
                    final category = entry.value;
                    final isSelected = index == _selectedCategoryIndex;
                    return Padding(
                      padding: EdgeInsets.only(right: 24.w),
                      child: _CategoryItem(
                        category: category,
                        isSelected: isSelected,
                        onTap: () {
                          setState(() {
                            _selectedCategoryIndex = index;
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            Expanded(
              child: Container(
                margin: EdgeInsets.fromLTRB(22.w, 0, 22.w, 0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.13),
                      blurRadius: 12.r,
                      offset: Offset(0, 0),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 17.h, 20.w, 0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              selectedCategory.name,
                              style: AppTypography.h3.copyWith(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF303030),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {},
                              child: Text(
                                'See All',
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 9.sp,
                                  color: const Color(0xFF303030),
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: GridView.builder(
                          padding: EdgeInsets.fromLTRB(20.w, 40.h, 20.w, 20.h),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 30.w,
                                mainAxisSpacing: 10.h,
                                childAspectRatio: 134.w / 220.h,
                              ),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            return _ProductCard(product: products[index]);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: -1,
        onTap: (index) {
          context.go('${AppRoutes.mainNavigation}?index=$index');
        },
      ),
    );
  }

  List<_GroceryProduct> _getProductsForCategory(String categoryId) {
    if (categoryId == 'fruits') {
      return _fruitProducts;
    }
    return [];
  }
}

class _CategoryItem extends StatelessWidget {
  const _CategoryItem({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final _GroceryCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64.w,
            height: 64.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(45.r),
              border: Border.all(
                color: isSelected
                    ? AppColors.promotionGreen
                    : const Color(0xFFE2E2E2),
                width: 1.w,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(45.r),
              child: category.imageAsset != null
                  ? Container(
                      color: category.backgroundColor != const Color(0xFFF5F5F5)
                          ? category.backgroundColor
                          : null,
                      child: Image.asset(
                        category.imageAsset!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: category.backgroundColor,
                            child: Center(
                              child: Text(
                                category.emoji ?? '🛒',
                                style: TextStyle(fontSize: 24.sp),
                              ),
                            ),
                          );
                        },
                      ),
                    )
                  : Container(
                      color: category.backgroundColor,
                      child: Center(
                        child: Text(
                          category.emoji ?? '🛒',
                          style: TextStyle(fontSize: 24.sp),
                        ),
                      ),
                    ),
            ),
          ),
          SizedBox(height: 7.h),
          Text(
            category.name,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: const Color(0xFF434343),
              height: 1.2,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatefulWidget {
  const _ProductCard({required this.product});

  final _GroceryProduct product;

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  String _getProductUnit() {
    final price = widget.product.price;
    if (price.contains('/')) {
      return price.split('/').last;
    }
    return 'piece';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push(
          AppRoutes.productDetail,
          extra: {
            'name': widget.product.name,
            'price': widget.product.price,
            'originalPrice': widget.product.originalPrice,
            'imageAsset': widget.product.imageAsset,
            'badge': widget.product.badge,
            'images': [
              widget.product.imageAsset,
            ], // Single image for now, can be expanded
          },
        );
      },
      child: SizedBox(
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 41.69.h,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.promotionGreen,
                  borderRadius: BorderRadius.circular(16.215.r),
                ),
              ),
            ),
            Positioned(
              left: 25.w,
              top: 0,
              child: SizedBox(
                width: 84.w,
                height: 84.h,
                child: Image.asset(
                  widget.product.imageAsset,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[200],
                      child: Icon(
                        Icons.image_outlined,
                        size: 40.w,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 89.78.h,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                    child: Text(
                      widget.product.name,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    widget.product.badge,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 6.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.product.originalPrice != null)
                        Text(
                          '₹ ${widget.product.originalPrice}',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFC9C9C9),
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      if (widget.product.originalPrice != null)
                        SizedBox(width: 6.w),
                      Text(
                        '₹ ${widget.product.price}',
                        style: AppTypography.h3.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 12.h,
              child: Center(
                child: GestureDetector(
                  onTap: () {
                    showProductAddToCartSheet(
                      context: context,
                      price: widget.product.price,
                      unit: _getProductUnit(),
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.491.w,
                      vertical: 8.491.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6.793.r),
                    ),
                    child: Text(
                      'Add to Cart',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.promotionGreen,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroceryCategory {
  const _GroceryCategory({
    required this.id,
    required this.name,
    this.imageAsset,
    this.emoji,
    this.backgroundColor = const Color(0xFFF5F5F5),
  });

  final String id;
  final String name;
  final String? imageAsset;
  final String? emoji;
  final Color backgroundColor;
}

class _GroceryProduct {
  const _GroceryProduct({
    required this.name,
    required this.price,
    required this.imageAsset,
    required this.badge,
    this.originalPrice,
  });

  final String name;
  final String price;
  final String imageAsset;
  final String badge;
  final String? originalPrice;
}

const List<_GroceryCategory> _groceryCategories = [
  _GroceryCategory(
    id: 'fruits',
    name: 'Fruits',
    imageAsset: 'assets/images/food/grocery_category_fruits_new.png',
  ),
  _GroceryCategory(
    id: 'household',
    name: 'Household',
    imageAsset: 'assets/images/food/grocery_category_household_new.png',
  ),
  _GroceryCategory(
    id: 'vegetables',
    name: 'Vegetables',
    imageAsset: 'assets/images/food/grocery_category_vegetables_new.png',
  ),
  _GroceryCategory(
    id: 'pet_care',
    name: 'Pet Care',
    imageAsset: 'assets/images/food/grocery_category_pet_care.png',
    backgroundColor: Color(0xFF794A38),
  ),
  _GroceryCategory(
    id: 'beverages',
    name: 'Beverages',
    imageAsset: 'assets/images/food/grocery_category_beverages.png',
  ),
  _GroceryCategory(
    id: 'snacks',
    name: 'Snacks',
    imageAsset: 'assets/images/food/grocery_category_snacks_new.png',
  ),
  _GroceryCategory(
    id: 'staples',
    name: 'Staples & Grains',
    imageAsset: 'assets/images/food/grocery_category_staples.png',
    backgroundColor: Color(0xFF794A38),
  ),
  _GroceryCategory(
    id: 'personal_care',
    name: 'Personal Care',
    imageAsset: 'assets/images/food/grocery_category_personal_care.png',
  ),
  _GroceryCategory(
    id: 'baby',
    name: 'Baby Needs',
    imageAsset: 'assets/images/food/grocery_category_baby_new.png',
  ),
  _GroceryCategory(
    id: 'dairy',
    name: 'Dairy & Bakery',
    imageAsset: 'assets/images/food/grocery_category_dairy_bakery.png',
    backgroundColor: Color(0xFF828A92),
  ),
  _GroceryCategory(
    id: 'ready_to_cook',
    name: 'Ready to Cook',
    imageAsset: 'assets/images/food/grocery_category_ready_to_cook.png',
  ),
  _GroceryCategory(
    id: 'kitchen',
    name: 'Kitchen Essentials',
    imageAsset: 'assets/images/food/grocery_category_kitchen_essentials.png',
  ),
];

const List<_GroceryProduct> _fruitProducts = [
  _GroceryProduct(
    name: 'Apple – Royal Gala',
    price: '210/kg',
    imageAsset: 'assets/images/food/grocery_apple_royal_gala.png',
    badge: 'New Launch',
    originalPrice: '250',
  ),
  _GroceryProduct(
    name: 'Banana – Yelakki',
    price: '45/kg',
    imageAsset: 'assets/images/food/grocery_banana_yelakki.png',
    badge: 'New Launch',
    originalPrice: '50',
  ),
  _GroceryProduct(
    name: 'Black Grapes',
    price: '95/kg',
    imageAsset: 'assets/images/food/grocery_black_grapes.png',
    badge: 'New Launch',
    originalPrice: '150',
  ),
  _GroceryProduct(
    name: 'Mango – Alphonso',
    price: '195/kg',
    imageAsset: 'assets/images/food/grocery_mango_alphonso.png',
    badge: 'New Launch',
    originalPrice: '252',
  ),
  _GroceryProduct(
    name: 'Watermelon – Kiran',
    price: '87/kg',
    imageAsset: 'assets/images/food/grocery_watermelon_kiran.png',
    badge: 'Weight 2.5-3 kg',
    originalPrice: '100',
  ),
  _GroceryProduct(
    name: 'Pineapple',
    price: '80/kg',
    imageAsset: 'assets/images/food/grocery_pineapple.png',
    badge: 'Weight 1.5-2.5 kg',
    originalPrice: '95',
  ),
];
