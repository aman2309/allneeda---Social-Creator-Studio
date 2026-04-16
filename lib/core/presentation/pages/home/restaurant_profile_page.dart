import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../core/presentation/pages/food/widgets/add_to_cart_sheet.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_typography.dart';
import '../../../../core/widgets/restaurant_menu_item_card.dart';
import '../../../../core/widgets/services_app_bar.dart';

/// Restaurant profile page showing restaurant details and menu items
class RestaurantProfilePage extends StatefulWidget {
  const RestaurantProfilePage({
    super.key,
    this.restaurantName = 'Wok & Roll Chinese',
    this.rating = 4.8,
    this.distance = '1.8km',
    this.deliveryTime = '18 min',
  });

  final String restaurantName;
  final double rating;
  final String distance;
  final String deliveryTime;

  @override
  State<RestaurantProfilePage> createState() => _RestaurantProfilePageState();
}

class _RestaurantProfilePageState extends State<RestaurantProfilePage> {
  late final PageController _headerPageController;
  int _currentHeaderPage = 0;

  static int _parsePrice(String priceString) {
    // Remove currency symbol and any whitespace, then parse
    final cleaned = priceString.replaceAll(RegExp(r'[₹,\s]'), '');
    return int.tryParse(cleaned) ?? 0;
  }

  static const List<String> _headerImages = [
    'assets/images/food/restaurant_view/restaurant_header_image_2.png',
    'assets/images/food/restaurant_view/restaurant_header_image_2.png',
  ];

  static const List<Map<String, String>> _menuItems = [
    {
      'image': 'assets/images/food/restaurant_view/menu_item_burger_1.png',
      'name': 'Burger Ferguson',
      'price': '₹ 150',
    },
    {
      'image': 'assets/images/food/restaurant_view/menu_item_burger_2.png',
      'name': "Rockin' Burgers",
      'price': '₹ 150',
    },
    {
      'image': 'assets/images/food/restaurant_view/menu_item_pizza_1.png',
      'name': 'Meat Pizza',
      'price': '₹ 150',
    },
    {
      'image': 'assets/images/food/restaurant_view/menu_item_pizza_2.png',
      'name': 'Meat Pizza',
      'price': '₹ 150',
    },
    {
      'image': 'assets/images/food/restaurant_view/menu_item_sandwich_1.png',
      'name': 'Chkn Sandwich',
      'price': '₹ 150',
    },
    {
      'image': 'assets/images/food/restaurant_view/menu_item_sandwich_2.png',
      'name': 'veg Sandwich',
      'price': '₹ 150',
    },
    {
      'image': 'assets/images/food/restaurant_view/menu_item_sandwich_3.png',
      'name': 'Corn Sandwich',
      'price': '₹ 150',
    },
    {
      'image': 'assets/images/food/restaurant_view/menu_item_dal_makhani.png',
      'name': 'dal makhani',
      'price': '₹ 150',
    },
    {
      'image': 'assets/images/food/restaurant_view/menu_item_kadai_paneer.png',
      'name': 'kadai paneer',
      'price': '₹ 150',
    },
  ];

  @override
  void initState() {
    super.initState();
    _headerPageController = PageController();
  }

  @override
  void dispose() {
    _headerPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    SizedBox(height: 16.h),
                    _buildRestaurantInfo(),
                    SizedBox(height: 16.h),
                    _buildSearchBar(),
                    SizedBox(height: 16.h),
                    _buildStoreMenuTitle(),
                    SizedBox(height: 16.h),
                    _buildMenuGrid(),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 190.418.h,
      child: Stack(
        children: [
          // Image carousel
          PageView.builder(
            controller: _headerPageController,
            onPageChanged: (index) {
              setState(() {
                _currentHeaderPage = index;
              });
            },
            itemCount: _headerImages.length,
            itemBuilder: (context, index) {
              return Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(24.r),
                      bottomRight: Radius.circular(24.r),
                    ),
                    child: Image.asset(
                      _headerImages[index],
                      width: 1.sw,
                      height: 190.418.h,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 1.sw,
                          height: 190.418.h,
                          color: Colors.grey[900],
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),

          // Back button
          Positioned(
            left: 25.01.w,
            top: 20.h,
            child: GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                width: 46.898.w,
                height: 46.898.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 24.w,
                    color: AppColors.brandRed,
                  ),
                ),
              ),
            ),
          ),
          // Discount badge
          Positioned(
            left: 5.w,
            bottom: 40.67.h,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: Color(0xffA11722),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(6.r),
                  topRight: Radius.circular(25.r),
                  bottomLeft: Radius.circular(6.r),
                  bottomRight: Radius.circular(6.r),
                ),
              ),
              child: Text(
                '25% OFF',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          // Carousel indicators
          Positioned(
            right: 22.5.w,
            bottom: 8.h,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                _headerImages.length,
                (index) => Container(
                  width: 5.36.w,
                  height: 5.36.w,
                  margin: EdgeInsets.only(right: 5.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index == _currentHeaderPage
                        ? Colors.white
                        : Colors.white.withOpacity(0.41),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRestaurantInfo() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 26.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Rating, Distance, Delivery Time row
          Row(
            children: [
              // Rating
              Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/food/restaurant_star_icon.svg',
                    width: 20.84.w,
                    height: 20.84.w,
                    colorFilter: const ColorFilter.mode(
                      AppColors.brandRed,
                      BlendMode.srcIn,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    widget.rating.toString(),
                    style: AppTypography.h2.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF181C2E),
                    ),
                  ),
                ],
              ),
              SizedBox(width: 20.w),
              // Distance
              Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/food/restaurant_location_icon.svg',
                    width: 21.w,
                    height: 21.w,
                    colorFilter: const ColorFilter.mode(
                      AppColors.brandRed,
                      BlendMode.srcIn,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    widget.distance,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 14.sp,
                      color: const Color(0xFF181C2E),
                    ),
                  ),
                ],
              ),
              SizedBox(width: 20.w),
              // Delivery Time
              Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/food/restaurant_clock_icon.svg',
                    width: 18.05.w,
                    height: 18.05.w,
                    colorFilter: const ColorFilter.mode(
                      AppColors.brandRed,
                      BlendMode.srcIn,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    widget.deliveryTime,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 12.sp,
                      color: const Color(0xFF181C2E),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 8.h),
          // Restaurant name
          Text(
            widget.restaurantName,
            style: AppTypography.h2.copyWith(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF303030),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 26.w),
      child: Container(
        height: 45.h,
        decoration: BoxDecoration(
          color: const Color(0xFFD9D9D9),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          children: [
            SizedBox(width: 23.w),
            Text(
              'Search for dishes',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 12.sp,
                color: const Color(0xFF181C2E),
              ),
            ),
            const Spacer(),
            SvgPicture.asset(
              'assets/icons/food/restaurant_search_icon.svg',
              width: 20.w,
              height: 20.w,
              colorFilter: const ColorFilter.mode(
                Color(0xFF181C2E),
                BlendMode.srcIn,
              ),
            ),
            SizedBox(width: 15.w),
            Container(
              width: 1.w,
              height: 29.h,
              color: const Color(0xFF181C2E).withOpacity(0.2),
            ),
            SizedBox(width: 15.w),
            SvgPicture.asset(
              'assets/icons/food/restaurant_mic_icon.svg',
              width: 20.w,
              height: 20.w,
              colorFilter: const ColorFilter.mode(
                Color(0xFF181C2E),
                BlendMode.srcIn,
              ),
            ),
            SizedBox(width: 15.w),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreMenuTitle() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 27.w),
      child: Text(
        'Store Menu',
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 16.sp,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF181C2E),
        ),
      ),
    );
  }

  Widget _buildMenuGrid() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 25.53.w),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h,
          childAspectRatio: 159.454 / 181.34,
        ),
        itemCount: _menuItems.length,
        itemBuilder: (context, index) {
          final item = _menuItems[index];
          return RestaurantMenuItemCard(
            imagePath: item['image']!,
            name: item['name']!,
            price: item['price']!,
            onAddTap: () {
              final basePrice = _parsePrice(item['price']!);
              showAddToCartSheet(
                context: context,
                basePrice: basePrice,
                onCheckout: () {
                  context.push(AppRoutes.yourCart);
                },
              );
            },
          );
        },
      ),
    );
  }
}
