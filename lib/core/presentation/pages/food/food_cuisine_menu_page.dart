import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/food/widgets/add_to_cart_sheet.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';

class FoodCuisineMenuPage extends StatelessWidget {
  const FoodCuisineMenuPage({super.key, required this.cuisineName});

  final String cuisineName;

  static int _parsePrice(String priceString) {
    // Remove currency symbol and any whitespace, then parse
    final cleaned = priceString.replaceAll(RegExp(r'[₹,\s]'), '');
    return int.tryParse(cleaned) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final menuItems = _MenuItems.sampleItems;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            _TitleSection(title: 'Explore $cuisineName Menus'),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(top: 13.h, bottom: 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Column(
                        children: [
                          ...menuItems.map(
                            (item) => _MenuItemCard(
                              item: item,
                              onAddToCart: () {
                                final basePrice =
                                    FoodCuisineMenuPage._parsePrice(item.price);
                                showAddToCartSheet(
                                  context: context,
                                  basePrice: basePrice,
                                  onCheckout: () {
                                    context.push(AppRoutes.yourCart);
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            BottomNavBar(
              currentIndex: -1,
              onTap: (index) {
                context.go('${AppRoutes.mainNavigation}?index=$index');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TitleSection extends StatelessWidget {
  const _TitleSection({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 22.w, top: 27.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Icon(Icons.arrow_back, size: 24.w, color: Colors.black),
          ),
          SizedBox(width: 20.w),
          Text(
            title,
            style: AppTypography.h3.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF303030),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItemCard extends StatelessWidget {
  const _MenuItemCard({required this.item, required this.onAddToCart});

  final _MenuItem item;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 9.h),
      child: Stack(
        children: [
          Container(
            height: 110.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15.r),
              image: DecorationImage(
                image: AssetImage('assets/images/food/menu_item_bg.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(14.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15.r),
                  child: Image.asset(
                    item.imagePath,
                    width: 111.w,
                    height: 78.h,
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF303030),
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        item.servingInfo,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF878787),
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item.price,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF181C2E),
                            ),
                          ),
                          GestureDetector(
                            onTap: onAddToCart,
                            child: Container(
                              width: 108.w,
                              height: 28.h,
                              decoration: BoxDecoration(
                                color: AppColors.brandRed,
                                borderRadius: BorderRadius.circular(5.r),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Add to Cart',
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 14.sp,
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
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem({
    required this.name,
    required this.servingInfo,
    required this.price,
    required this.imagePath,
  });

  final String name;
  final String servingInfo;
  final String price;
  final String imagePath;
}

class _MenuItems {
  static List<_MenuItem> get sampleItems => [
    const _MenuItem(
      name: 'Paneer Butter Masala Tray',
      servingInfo: 'Serves 20',
      price: '₹2500',
      imagePath: 'assets/images/food/menu_paneer_butter_masala.png',
    ),
    const _MenuItem(
      name: 'Veg Samosa',
      servingInfo: '100 pcs',
      price: '₹1200',
      imagePath: 'assets/images/food/menu_veg_samosa.png',
    ),
    const _MenuItem(
      name: 'Gulab Jamun',
      servingInfo: '100 pcs',
      price: '₹900',
      imagePath: 'assets/images/food/menu_gulab_jamun.png',
    ),
    const _MenuItem(
      name: 'Jeera Rice Tray',
      servingInfo: 'Serves 20',
      price: '₹1800',
      imagePath: 'assets/images/food/menu_jeera_rice.png',
    ),
    const _MenuItem(
      name: 'Roti Pack',
      servingInfo: '50 pcs',
      price: '₹900',
      imagePath: 'assets/images/food/menu_roti_pack.png',
    ),
  ];
}
