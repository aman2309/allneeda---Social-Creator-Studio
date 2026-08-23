import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Product detail page shown when Add to Cart or Buy Now is clicked from ExploreDetailDialog
class ExploreProductDetailPage extends StatefulWidget {
  const ExploreProductDetailPage({
    super.key,
    this.productImage,
    this.productName = 'pepperoni pizza',
    this.productDescription =
        'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s',
    this.price = '\$ 15.99',
    this.priceNote = 'Including taxes and duties',
  });

  final String? productImage;
  final String productName;
  final String productDescription;
  final String price;
  final String priceNote;

  @override
  State<ExploreProductDetailPage> createState() =>
      _ExploreProductDetailPageState();
}

class _ExploreProductDetailPageState extends State<ExploreProductDetailPage> {
  int _currentImageIndex = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 15.h),
                  _buildHeader(),
                  SizedBox(height: 20.h),
                  _buildMainImage(),
                  SizedBox(height: 6.h),
                  _buildPaginationDots(),
                  SizedBox(height: 16.h),
                  _buildThumbnailImages(),
                  SizedBox(height: 24.h),
                  _buildProductInfo(),
                  SizedBox(height: 16.h),
                  _buildSuggestedItems(),
                  SizedBox(height: 90.h),
                ],
              ),
            ),
            _buildBuyNowButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 0, 18.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Center(
                child: SvgPicture.asset(
                  'assets/icons/social/explore_detail_back_arrow.svg',
                  width: 8.w,
                  height: 14.h,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainImage() {
    return SizedBox(
      height: 181.293.h,
      width: 251.w,
      child: Center(
        child: Image.asset(
          widget.productImage ??
              'assets/images/social/explore_detail_product_pizza.webp',
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[900],
              child: Center(
                child: Icon(
                  Icons.image_not_supported,
                  size: 60.w,
                  color: Colors.grey[600],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPaginationDots() {
    return Center(
      child: SizedBox(
        height: 6.h,
        width: 58.w,
        child: Image.asset(
          'assets/images/social/explore_detail_pagination_dots.webp',
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 16.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                    ),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  width: 4.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  width: 4.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildThumbnailImages() {
    final thumbnails = [
      widget.productImage ??
          'assets/images/social/explore_detail_product_pizza.webp',
      widget.productImage ??
          'assets/images/social/explore_detail_product_pizza.webp',
      widget.productImage ??
          'assets/images/social/explore_detail_product_pizza.webp',
    ];

    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(thumbnails.length, (index) {
          final isSelected = index == _currentImageIndex;
          return GestureDetector(
            onTap: () {
              setState(() {
                _currentImageIndex = index;
              });
            },
            child: Container(
              margin: EdgeInsets.only(
                right: index < thumbnails.length - 1 ? 16.w : 0,
              ),
              width: 73.w,
              height: 73.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22.r),
                border: isSelected
                    ? Border.all(
                        color: const Color(0xFFCF2039).withValues(alpha: 0.5),
                        width: 1.5.w,
                      )
                    : null,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22.r),
                child: Image.asset(
                  thumbnails[index],
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[800],
                      child: Center(
                        child: Icon(
                          Icons.image_not_supported,
                          size: 30.w,
                          color: Colors.grey[600],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildProductInfo() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 23.51.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.productName,
            style: AppTypography.h3.copyWith(
              fontSize: 24.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 13.h),
          Text(
            widget.productDescription,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              color: Colors.white.withValues(alpha: 0.8),
              height: 1.33,
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                widget.price,
                style: AppTypography.bodyLarge.copyWith(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                width: 1.w,
                height: 16.h,
                color: const Color(0xFFB2B2B2),
              ),
              SizedBox(width: 8.w),
              Text(
                widget.priceNote,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestedItems() {
    final suggestedItems = [
      {
        'image': 'assets/images/social/explore_detail_suggested_burger_1.webp',
        'name': 'Burger',
        'price': '\$ 19.99',
      },
      {
        'image': 'assets/images/social/explore_detail_suggested_burger_2.webp',
        'name': 'Burger',
        'price': '\$ 19.99',
      },
      {
        'image': 'assets/images/social/explore_detail_suggested_burger_3.webp',
        'name': 'Burger',
        'price': '\$ 19.99',
      },
      {
        'image': 'assets/images/social/explore_detail_suggested_burger_4.webp',
        'name': 'Burger',
        'price': '\$ 19.99',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 23.51.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Suggested items',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              SizedBox(
                width: 46.w,
                height: 4.h,
                child: SvgPicture.asset(
                  'assets/icons/social/explore_detail_suggested_arrow.svg',
                  fit: BoxFit.contain,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                  errorBuilder: (context, error, stackTrace) {
                    return Row(
                      children: [
                        Container(
                          width: 16.w,
                          height: 4.h,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                            ),
                            borderRadius: BorderRadius.circular(2.r),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          width: 4.w,
                          height: 4.h,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          width: 4.w,
                          height: 4.h,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 17.h),
        SizedBox(
          height: 182.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 23.51.w),
            itemCount: suggestedItems.length,
            itemBuilder: (context, index) {
              final item = suggestedItems[index];
              return Container(
                width: 128.w,
                margin: EdgeInsets.only(
                  right: index < suggestedItems.length - 1 ? 6.w : 0,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF353536),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 76.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(16.r),
                          topRight: Radius.circular(16.r),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(16.r),
                          topRight: Radius.circular(16.r),
                        ),
                        child: Image.asset(
                          item['image'] as String,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[800],
                              child: Center(
                                child: Icon(
                                  Icons.image_not_supported,
                                  size: 30.w,
                                  color: Colors.grey[600],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(12.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['name'] as String,
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 10.sp,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            item['price'] as String,
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6.w,
                              vertical: 3.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(66.r),
                            ),
                            child: Text(
                              'Free shipping',
                              style: AppTypography.caption.copyWith(
                                fontSize: 8.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF14AE5C),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBuyNowButton() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 90.h,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              const Color(0xFF111111).withValues(alpha: 0.5),
              const Color(0xFF111111),
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/social/explore_detail_bottom_bg.webp',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(color: const Color(0xFF111111));
                },
              ),
            ),
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: GestureDetector(
                  onTap: () {
                    // Handle buy now action
                  },
                  child: Container(
                    height: 49.h,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                      ),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Center(
                      child: Text(
                        'Buy Now',
                        style: AppTypography.bodyLarge.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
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
