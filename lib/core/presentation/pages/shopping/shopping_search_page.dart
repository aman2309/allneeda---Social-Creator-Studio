import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';

class ShoppingSearchPage extends StatelessWidget {
  const ShoppingSearchPage({super.key});

  static final List<String> _recentKeywords = [
    'Tablets',
    'Mobiles',
    'Card Reader',
    'Electronics',
    'Exotics Fruits',
    'Home care',
  ];

  static final List<_SearchResultProduct> _searchResults = [
    const _SearchResultProduct(
      imageAsset: 'assets/images/shopping/prestige_sandwich_maker.png',
      title: 'Prestige Sandwich Maker – 2 Slice (Black)',
      price: 'Price: ₹1,199 (MRP ₹1,599)',
      badge: '🔥 Best Seller',
    ),
    const _SearchResultProduct(
      imageAsset: 'assets/images/shopping/huawei_freebuds_4i.png',
      title: 'Pigeon Sandwich Grill XL – 750W',
      price: 'Price: ₹1,299',
      badge: '🏷️ Extra 10% off',
    ),
    const _SearchResultProduct(
      imageAsset: 'assets/images/shopping/adidas_sports_shoe.png',
      title: 'Bajaj Majesty Sandwich Maker – White',
      price: 'Price: ₹1,299',
      badge: '🔥 Best Seller',
    ),
    const _SearchResultProduct(
      imageAsset: 'assets/images/shopping/apple_watch_series_3.png',
      title: 'Wonderchef Dual Sandwich Press – 1000W',
      price: 'Price: ₹2,299',
      badge: '🏷️ Extra 25% off',
    ),
  ];

  static final List<_SuggestedCategory> _suggestedCategories = [
    const _SuggestedCategory(
      imageAsset: 'assets/images/home_services/home_appliance_repairs.png',
      title: 'TVs & Appliances',
      rating: '4.7',
    ),
    const _SuggestedCategory(
      imageAsset: 'assets/images/deals/deals_household_products.png',
      title: 'Home & Kitchen',
      rating: '4.3',
    ),
    const _SuggestedCategory(
      imageAsset: 'assets/images/home_services/home_pest_control.png',
      title: 'Travel & Luggage',
      rating: '4.0',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 22.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 18.h),
                    _buildSearchBar(),
                    SizedBox(height: 18.h),
                    _buildRecentKeywords(),
                    SizedBox(height: 18.h),
                    _buildSearchResults(context),
                    SizedBox(height: 18.h),
                    _buildSuggestedCategories(),
                    SizedBox(height: 100.h),
                  ],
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

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(22.w, 16.h, 22.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 45.w,
              height: 45.w,
              decoration: BoxDecoration(
                color: const Color(0xFFF7F7F7),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18.w,
                color: AppColors.lightBlack,
              ),
            ),
          ),
          SizedBox(width: 18.w),
          Text(
            'Search',
            style: AppTypography.h3.copyWith(
              fontSize: 17.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return GestureDetector(
      onTap: () {
        // Search bar is already on search page, could focus or show keyboard
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 49.h,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7F7),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFFF3F3F3), width: 1.w),
        ),
        child: Row(
          children: [
            SizedBox(width: 10.w),
            Icon(
              Icons.search_rounded,
              size: 24.w,
              color: const Color(0xFF616161),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12.sp,
                    color: const Color(0xFF616161),
                  ),
                  children: [
                    TextSpan(
                      text: 'Sand',
                      style: TextStyle(color: const Color(0xFF474747)),
                    ),
                    const TextSpan(text: 'wich Maker'),
                  ],
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                // Handle filter tap
              },
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 24.w,
                height: 24.w,
                margin: EdgeInsets.only(right: 10.w),
                child: Icon(
                  Icons.tune_rounded,
                  size: 24.w,
                  color: const Color(0xFF616161),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentKeywords() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Keywords',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(height: 4.h),
        SizedBox(
          height: 56.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _recentKeywords.length,
            separatorBuilder: (_, __) => SizedBox(width: 7.w),
            itemBuilder: (context, index) {
              final keyword = _recentKeywords[index];
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 13.h),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFFEDEDED),
                    width: 2.w,
                  ),
                  borderRadius: BorderRadius.circular(33.r),
                ),
                child: Center(
                  child: Text(
                    keyword,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      color: AppColors.lightBlack,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResults(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Search Results',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(height: 14.h),
        SizedBox(
          height: 188.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _searchResults.length,
            separatorBuilder: (_, __) => SizedBox(width: 11.51.w),
            itemBuilder: (context, index) {
              final product = _searchResults[index];
              return _buildProductCard(context, product);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildProductCard(BuildContext context, _SearchResultProduct product) {
    return GestureDetector(
      onTap: () {
        context.push(
          AppRoutes.productDetail,
          extra: {
            'name': product.title,
            'price': product.price,
            'imageAsset': product.imageAsset,
            'badge': product.badge,
            'images': [product.imageAsset],
          },
        );
      },
      child: Container(
        width: 151.66.w,
        padding: EdgeInsets.symmetric(horizontal: 0, vertical: 5.416.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.125.r),
          border: Border.all(color: const Color(0xFFD3D3D3), width: 0.677.w),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 69.737.h,
              width: 124.578.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.522.r),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.522.r),
                child: Image.asset(
                  product.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[200],
                      child: Icon(
                        Icons.image_outlined,
                        size: 30.w,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: 6.771.h),
            SizedBox(
              width: 124.578.w,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 9.227.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.lightBlack,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 1.318.h),
                  Text(
                    product.price,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 9.479.sp,
                      color: const Color(0xFF7E7E7E),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(height: 6.771.h),
            Text(
              product.badge,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 9.227.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.lightBlack,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 6.771.h),
            GestureDetector(
              onTap: () {
                // Handle add to cart
              },
              child: Container(
                width: 124.578.w,
                height: 25.728.h,
                decoration: BoxDecoration(
                  color: AppColors.promotionGreen,
                  borderRadius: BorderRadius.circular(30.975.r),
                  border: Border.all(
                    color: AppColors.promotionGreen,
                    width: 0.677.w,
                  ),
                ),
                child: Center(
                  child: Text(
                    'Add',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 7.909.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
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

  Widget _buildSuggestedCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Suggested Categories',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(height: 9.h),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _suggestedCategories.length,
          separatorBuilder: (_, __) => Divider(
            height: 0,
            thickness: 1.h,
            color: const Color(0xFFE0E0E0),
          ),
          itemBuilder: (context, index) {
            final category = _suggestedCategories[index];
            return _buildCategoryItem(category);
          },
        ),
      ],
    );
  }

  Widget _buildCategoryItem(_SuggestedCategory category) {
    return GestureDetector(
      onTap: () {
        // Navigate to category
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
        height: 70.h,
        child: Row(
          children: [
            Container(
              margin: EdgeInsets.only(right: 10.w),

              width: 60.w,
              height: 50.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: Image.asset(
                  category.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[200],
                      child: Icon(
                        Icons.image_outlined,
                        size: 30.w,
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
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.brandRed,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      Icon(
                        Icons.star_rounded,
                        size: 15.w,
                        color: const Color(0xFFFFD700),
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        category.rating,
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 16.sp,
                          color: const Color(0xFFE0E0E0),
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
    );
  }
}

class _SearchResultProduct {
  const _SearchResultProduct({
    required this.imageAsset,
    required this.title,
    required this.price,
    required this.badge,
  });

  final String imageAsset;
  final String title;
  final String price;
  final String badge;
}

class _SuggestedCategory {
  const _SuggestedCategory({
    required this.imageAsset,
    required this.title,
    required this.rating,
  });

  final String imageAsset;
  final String title;
  final String rating;
}
