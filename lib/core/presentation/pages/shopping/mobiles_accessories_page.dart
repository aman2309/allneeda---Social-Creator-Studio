import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/food/widgets/add_to_cart_sheet.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';

class MobilesAccessoriesPage extends StatelessWidget {
  const MobilesAccessoriesPage({super.key});

  static final List<_ProductItem> _products = [
    const _ProductItem(
      imageAsset: 'assets/images/shopping/iphone_15_128gb_blue.png',
      title: 'iPhone 15 – 128GB (Blue)',
      price: '₹74,999',
      originalPrice: '₹79,900',
      description: 'A16 Bionic | Dual Camera | iOS 17 | 128GB',
      status: '🟢 In Stock | 🔥 New Launch',
    ),
    const _ProductItem(
      imageAsset: 'assets/images/shopping/samsung_galaxy_s23_ultra.png',
      title: 'Samsung Galaxy S23 Ultra – 256GB (Black)',
      price: '₹1,09,999',
      originalPrice: null,
      description: '🧠 Snapdragon 8 Gen 2 | 200MP Camera',
      status: '🟢 In Stock | 🏷️ Up to ₹8,000 Cashback',
    ),
    const _ProductItem(
      imageAsset: 'assets/images/shopping/oneplus_nord_ce3_lite.png',
      title: 'OnePlus Nord CE 3 Lite – 128GB (Pastel Lime)',
      price: '₹18,999',
      originalPrice: '₹21,999',
      description: '🧠 Snapdragon 695 | 108MP Camera',
      status: '🟢 In Stock | 💸 Deal of the Day',
    ),
    const _ProductItem(
      imageAsset: 'assets/images/shopping/realme_buds_t300.png',
      title: 'Realme Buds T300 – ANC Earbuds',
      price: '₹2,299',
      originalPrice: null,
      description: '🎵 30 hrs Battery | 360° Audio',
      status: '🟣 Top Rated | ⚪ Colors: Black / White',
    ),
    const _ProductItem(
      imageAsset: 'assets/images/shopping/mi_power_bank_10000mah.png',
      title: 'Mi 10000mAh Power Bank 3i – Fast Charging',
      price: '₹999',
      originalPrice: '₹1,299',
      description: '🔋 18W Dual Output | Slim Metal Body',
      status: '🔵 Bestseller | 💸 Deal of the Day',
    ),
    const _ProductItem(
      imageAsset: 'assets/images/shopping/spigen_tough_armor_case.png',
      title: 'Spigen Tough Armor Case – iPhone 14',
      price: '₹1,299',
      originalPrice: null,
      description: '⚙️ Shockproof, Magnetic Mount Compatible',
      status: '🛡️ Rugged Matte Black Finish',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false, locationName: 'New York'),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 18.h),
                    _buildHeader(context),
                    SizedBox(height: 16.h),
                    _buildSearchBar(context),
                    SizedBox(height: 16.h),
                    _buildProductList(),
                    SizedBox(height: 100.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 0,
        onTap: (index) {
          context.go('${AppRoutes.mainNavigation}?index=$index');
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => context.pop(),
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.arrow_back,
              size: 18.w,
              color: AppColors.lightBlack,
            ),
          ),
        ),
        SizedBox(width: 14.w),
        Text(
          'Mobiles & Accessories',
          style: AppTypography.h3.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.lightBlack,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push(AppRoutes.shoppingSearch);
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 49.h,
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7F7),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFFF3F3F3), width: 1.w),
        ),
        child: Row(
          children: [
            Icon(Icons.search_rounded, size: 24.w, color: Colors.grey[600]),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                'Search Here',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  color: Colors.grey[600],
                ),
              ),
            ),
            Icon(Icons.filter_list, size: 24.w, color: Colors.grey[600]),
          ],
        ),
      ),
    );
  }

  Widget _buildProductList() {
    return Column(
      children: _products.map((product) {
        return Padding(
          padding: EdgeInsets.only(bottom: 22.h),
          child: _ProductCard(product: product),
        );
      }).toList(),
    );
  }
}

class _ProductItem {
  const _ProductItem({
    required this.imageAsset,
    required this.title,
    required this.price,
    this.originalPrice,
    required this.description,
    required this.status,
  });

  final String imageAsset;
  final String title;
  final String price;
  final String? originalPrice;
  final String description;
  final String status;
}

class _ProductCard extends StatefulWidget {
  const _ProductCard({required this.product});

  final _ProductItem product;

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  bool _isFavorite = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push(
          AppRoutes.productDetail,
          extra: {
            'name': widget.product.title,
            'price': widget.product.price,
            'originalPrice':
                widget.product.originalPrice ?? widget.product.price,
            'imageAsset': widget.product.imageAsset,
            'badge': widget.product.status,
            'images': [widget.product.imageAsset],
          },
        );
      },
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13.628.r),
          border: Border.all(color: const Color(0xFFDBDBDB), width: 0.973.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 3.894.r,
              offset: Offset(0, 0),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 83.713.w,
                  height: 100.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18.495.r),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18.495.r),
                    child: Image.asset(
                      widget.product.imageAsset,
                      fit: BoxFit.cover,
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
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SizedBox(height: 5.h),
                      Text(
                        widget.product.title,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF303030),
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 2.h),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Price: ${widget.product.price}',
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                          if (widget.product.originalPrice != null) ...[
                            SizedBox(width: 6.w),
                            Text(
                              '(MRP ${widget.product.originalPrice})',
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF9A9A9A),
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        widget.product.description,
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6C6C6C),
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        widget.product.status,
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6C6C6C),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 4.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 4.h),
              child: Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.shopping_cart,
                      label: 'Add To Cart',
                      onTap: () {
                        showProductAddToCartSheet(
                          context: context,
                          price: widget.product.price,
                          unit: 'piece',
                        );
                      },
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: _buildActionButton(
                      icon: _isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      label: _isFavorite ? 'Favorited' : 'Add To Favorite',
                      onTap: () {
                        setState(() {
                          _isFavorite = !_isFavorite;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 5.h),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 9.734.w, vertical: 9.734.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(45.75.r),
          border: Border.all(color: AppColors.promotionGreen, width: 1.w),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17.521.w, color: AppColors.promotionGreen),
            SizedBox(width: 9.734.w),
            Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.promotionGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
