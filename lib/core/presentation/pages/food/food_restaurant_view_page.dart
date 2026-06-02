import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/food/widgets/add_to_cart_sheet.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';

class FoodRestaurantViewPage extends StatefulWidget {
  const FoodRestaurantViewPage({
    super.key,
    this.restaurantName = 'Spice Villa (Indian Cuisine)',
    this.rating = 4.6,
    this.deliveryLocation = 'JP Nagar',
    this.description =
        'Maecenas sed diam eget risus varius blandit sit amet non magna. Integer posuere erat',
    this.tags = 'Wedding, Birthday, Housewarming',
    this.minOrder = '₹2000',
  });

  final String restaurantName;
  final double rating;
  final String deliveryLocation;
  final String description;
  final String tags;
  final String minOrder;

  @override
  State<FoodRestaurantViewPage> createState() => _FoodRestaurantViewPageState();
}

class _FoodRestaurantViewPageState extends State<FoodRestaurantViewPage> {
  late final PageController _carouselController;
  int _currentCarouselIndex = 0;

  static const List<String> _carouselImages = [
    'assets/images/food/restaurant_view/restaurant_carousel_1.png',
    'assets/images/food/restaurant_view/restaurant_carousel_2.png',
    'assets/images/food/restaurant_view/restaurant_carousel_3.png',
  ];

  static const List<_MenuItem> _menuItems = [
    _MenuItem(
      name: 'Paneer Butter Masala Tray',
      servingInfo: 'Serves 20',
      price: '₹2500',
      imagePath:
          'assets/images/food/restaurant_view/menu_paneer_butter_masala.png',
    ),
    _MenuItem(
      name: 'Veg Samosa',
      servingInfo: '100 pcs',
      price: '₹1200',
      imagePath: 'assets/images/food/restaurant_view/menu_veg_samosa.png',
    ),
    _MenuItem(
      name: 'Jeera Rice Tray',
      servingInfo: 'Serves 20',
      price: '₹1800',
      imagePath: 'assets/images/food/restaurant_view/menu_jeera_rice.png',
    ),
    _MenuItem(
      name: 'Gulab Jamun',
      servingInfo: '100 pcs',
      price: '₹900',
      imagePath: 'assets/images/food/restaurant_view/menu_gulab_jamun.png',
    ),
    _MenuItem(
      name: 'Roti Pack',
      servingInfo: '50 pcs',
      price: '₹900',
      imagePath: 'assets/images/food/restaurant_view/menu_roti_pack.png',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _carouselController = PageController();
  }

  @override
  void dispose() {
    _carouselController.dispose();
    super.dispose();
  }

  static int _parsePrice(String priceString) {
    // Remove currency symbol and any whitespace, then parse
    final cleaned = priceString.replaceAll(RegExp(r'[₹,\s]'), '');
    return int.tryParse(cleaned) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCarouselSection(),
                    SizedBox(height: 24.h),
                    _buildRestaurantInfo(),
                    SizedBox(height: 16.h),
                    _buildMenuSection(),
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

  Widget _buildCarouselSection() {
    return SizedBox(
      height: 200.h,
      child: Stack(
        children: [
          // Carousel images
          PageView.builder(
            controller: _carouselController,
            onPageChanged: (index) {
              setState(() {
                _currentCarouselIndex = index;
              });
            },
            itemCount: _carouselImages.length,
            itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24.r),
                  bottomRight: Radius.circular(24.r),
                ),
                child: Image.asset(
                  _carouselImages[index],
                  width: 1.sw,
                  height: 333.h,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 1.sw,
                      height: 333.h,
                      color: Colors.grey[300],
                    );
                  },
                ),
              );
            },
          ),
          // // Gradient overlay
          // Positioned(
          //   top: -3.h,
          //   left: 0,
          //   right: 0,
          //   height: 200.h,
          //   child: Container(
          //     decoration: BoxDecoration(
          //       gradient: LinearGradient(
          //         begin: Alignment.topCenter,
          //         end: Alignment.bottomCenter,
          //         colors: [Colors.black, Colors.transparent],
          //       ),
          //     ),
          //   ),
          // ),
          // Back button
          Positioned(
            left: 25.01.w,
            top: 20.h,
            child: GestureDetector(
              onTap: () => context.pop(),
              child: SizedBox(
                width: 46.898.w,
                height: 46.898.w,
                child: SvgPicture.asset(
                  'assets/icons/food/restaurant_view_back_arrow.svg',
                  width: 46.898.w,
                  height: 46.898.w,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 46.898.w,
                      height: 46.898.w,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                        size: 20.w,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          // Min order badge
          Positioned(
            left: 5.w,
            bottom: 40.h,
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
                '${widget.minOrder} min order',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          // Carousel indicators
          Positioned(
            left: 143.w,
            bottom: 8.h,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                _carouselImages.length,
                (index) => Container(
                  width: 5.36.w,
                  height: 5.36.w,
                  margin: EdgeInsets.symmetric(horizontal: 2.5.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index == _currentCarouselIndex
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
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/food/restaurant_view_star.svg',
                    width: 20.84.w,
                    height: 20.84.w,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    widget.rating.toString(),
                    style: AppTypography.h6.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF181C2E),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/food/restaurant_view_location.svg',
                    width: 21.w,
                    height: 21.w,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'Delivers to: ${widget.deliveryLocation}',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 14.sp,
                      color: const Color(0xFF181C2E),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            widget.restaurantName,
            style: AppTypography.h2.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF303030),
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            widget.description,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 13.sp,
              height: 1.71,
              color: const Color(0xFFABABAB),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            widget.tags,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 13.sp,
              color: const Color(0xFF919090),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🧾 Menu:',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF181C2E),
            ),
          ),
          SizedBox(height: 9.h),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _menuItems.length,
            itemBuilder: (context, index) {
              final item = _menuItems[index];
              return _MenuItemCard(
                item: item,
                onAddToCart: () {
                  final basePrice = _parsePrice(item.price);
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
      decoration: BoxDecoration(
        // shadow
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Container(
            height: 110.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15.r),
              image: const DecorationImage(
                image: AssetImage('assets/images/food/menu_item_bg.png'),
                fit: BoxFit.cover,
              ),
              color: Colors.white,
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
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 111.w,
                        height: 78.h,
                        color: Colors.grey[300],
                        child: Icon(
                          Icons.image_not_supported,
                          size: 24.w,
                          color: Colors.grey[600],
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
                          Flexible(
                            child: Text(
                              item.price,
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF181C2E),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 8.w),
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
