import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/services_drawer.dart';

class OpenCartPage extends StatefulWidget {
  const OpenCartPage({super.key});

  @override
  State<OpenCartPage> createState() => _OpenCartPageState();
}

class _OpenCartPageState extends State<OpenCartPage> {
  final List<_OpenCart> _openCarts = [
    _OpenCart(
      vendorName: 'Goodluck Coffee House',
      vendorLogoAsset:
          'assets/images/food/services/store_logo_burger_badge.png',
      items: const [
        _OpenCartItem(
          name: 'Clsc Chkn Burger',
          imageAsset: 'assets/images/food/food_chicken_burger.png',
        ),
        _OpenCartItem(
          name: 'Cheezy Marg Pizza',
          imageAsset: 'assets/images/food/services/food_item_pizzas.png',
        ),
      ],
    ),
    _OpenCart(
      vendorName: 'Mahani Mart',
      vendorLogoAsset: 'assets/images/food/services/store_logo_green_leaf.png',
      items: const [
        _OpenCartItem(
          name: 'Harpic Power Plus',
          imageAsset: 'assets/images/deals/deals_household_products.png',
        ),
        _OpenCartItem(
          name: 'Apple (Premium)',
          imageAsset: 'assets/images/deals/deals_fresh_fruits.png',
        ),
      ],
    ),
    _OpenCart(
      vendorName: 'Bhuvan Electronics',
      vendorLogoAsset: 'assets/images/food/services/store_logo_green_seal.png',
      items: const [
        _OpenCartItem(
          name: 'Prestige Sand. Maker',
          imageAsset: 'assets/images/featured/product_airpods_pro.png',
        ),
        _OpenCartItem(
          name: 'iPhone 15 - 128GB',
          imageAsset: 'assets/images/featured/product_iphone15.png',
        ),
      ],
    ),
    _OpenCart(
      vendorName: 'Spice Villa (Indian Cuisine)',
      vendorLogoAsset:
          'assets/images/food/services/stores/store_spice_villa.png',
      items: const [
        _OpenCartItem(
          name: 'Veg Biryani Tray',
          imageAsset: 'assets/images/food/food_chicken_biryani.png',
        ),
        _OpenCartItem(
          name: 'Salad Bowl Set',
          imageAsset: 'assets/images/food/services/food_item_drinks.png',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const ServicesDrawer(),
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            _OpenCartHeader(
              title: localizations?.openCartTitle ?? 'Open Carts',
              onBack: () {
                print("onBack");
                context.pop();
              },
            ),
            ListView.separated(
              padding: EdgeInsets.only(
                left: 20.w,
                right: 20.w,
                top: 80.h,
                bottom: 10.h,
              ),
              itemCount: _openCarts.length,
              separatorBuilder: (context, index) =>
                  index == _openCarts.length - 1
                  ? SizedBox.shrink()
                  : SizedBox(height: 20.h),
              itemBuilder: (context, index) {
                final cart = _openCarts[index];
                return _OpenCartCard(
                  cart: cart,
                  viewCartLabel: localizations?.cartViewCart ?? 'View Cart',
                  addItemLabel: localizations?.cartAddItem ?? 'Add Item',
                  onViewCart: () => _onViewCart(cart),
                  onAddItem: () => _onAddItem(cart),
                  onRemove: () => _removeCart(cart),
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 3,
        onTap: (index) {
          context.go('${AppRoutes.mainNavigation}?index=$index');
        },
      ),
    );
  }

  void _onViewCart(_OpenCart cart) {
    context.push(AppRoutes.orders);
  }

  void _onAddItem(_OpenCart cart) {
    // Check if this is the Mahani Mart cart (grocery store)
    if (cart.vendorName == 'Mahani Mart') {
      context.push(
        '${AppRoutes.groceryStoreDetail}?storeName=${Uri.encodeComponent(cart.vendorName)}',
      );
      return;
    }

    // Check if this is the Bhuvan Electronics cart (shopping)
    if (cart.vendorName == 'Bhuvan Electronics') {
      context.push(AppRoutes.shoppingDeals);
      return;
    }

    // Check if this is the Spice Villa cart (catering)
    if (cart.vendorName == 'Spice Villa (Indian Cuisine)') {
      context.push('${AppRoutes.foodServices}?category=catering');
      return;
    }

    // Check if this is a food cart by checking vendor name or items
    final isFoodCart = _isFoodCart(cart);

    if (isFoodCart) {
      context.push(AppRoutes.allCategories);
    } else {
      final localizations = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${localizations?.cartAddItem ?? 'Add Item'} - '
              '${localizations?.proBizComingSoon ?? 'Coming soon'}',
            ),
          ),
        );
    }
  }

  bool _isFoodCart(_OpenCart cart) {
    // Check if vendor name suggests it's a food vendor
    final vendorName = cart.vendorName.toLowerCase();
    final foodKeywords = [
      'coffee',
      'restaurant',
      'cafe',
      'food',
      'pizza',
      'burger',
      'cuisine',
      'spice',
      'villa',
      'mart', // Grocery stores are also food-related
      'store', // Food stores
    ];

    return foodKeywords.any((keyword) => vendorName.contains(keyword));
  }

  void _removeCart(_OpenCart cart) {
    setState(() {
      _openCarts.remove(cart);
    });
  }
}

class _OpenCartHeader extends StatelessWidget {
  const _OpenCartHeader({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  print("onBack");
                  onBack();
                },
                child: Icon(
                  Icons.arrow_back,
                  size: 22.w,
                  color: AppColors.lightBlack,
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                title,
                style: AppTypography.h3.copyWith(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.lightBlack,
                ),
              ),
            ],
          ),
          Opacity(
            opacity: 0.5,
            child: Image.asset(
              'assets/images/orders/shopping_cart_icon.png',
              width: 100.w,
              height: 100.w,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}

class _OpenCartCard extends StatelessWidget {
  const _OpenCartCard({
    required this.cart,
    required this.viewCartLabel,
    required this.addItemLabel,
    required this.onViewCart,
    required this.onAddItem,
    required this.onRemove,
  });

  final _OpenCart cart;
  final String viewCartLabel;
  final String addItemLabel;
  final VoidCallback onViewCart;
  final VoidCallback onAddItem;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(17.r),
        border: Border.all(color: const Color(0xFFCACACA)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15.r),
                child: Image.asset(
                  cart.vendorLogoAsset,
                  width: 32.w,
                  height: 32.w,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  cart.vendorName,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightBlack,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onRemove,
                child: Icon(
                  Icons.delete_outline,
                  size: 22.w,
                  color: const Color(0xFF6D6D6D),
                ),
              ),
            ],
          ),
          SizedBox(height: 18.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 16.h,
            children: cart.items
                .map((item) => _CartProductTile(item: item))
                .toList(),
          ),
          SizedBox(height: 18.h),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: onViewCart,
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFE8E8E8),
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                  ),
                  child: Text(
                    viewCartLabel,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.lightBlack,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: TextButton(
                  onPressed: onAddItem,
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.brandRed,
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                  ),
                  child: Text(
                    addItemLabel,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CartProductTile extends StatelessWidget {
  const _CartProductTile({required this.item});

  final _OpenCartItem item;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            item.name,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF676767),
            ),
          ),
          SizedBox(height: 8.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(18.r),
            child: Image.asset(
              item.imageAsset,
              width: 82.w,
              height: 70.h,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }
}

class _OpenCart {
  _OpenCart({
    required this.vendorName,
    required this.vendorLogoAsset,
    required this.items,
  });

  final String vendorName;
  final String vendorLogoAsset;
  final List<_OpenCartItem> items;
}

class _OpenCartItem {
  const _OpenCartItem({required this.name, required this.imageAsset});

  final String name;
  final String imageAsset;
}
