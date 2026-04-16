import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/food/widgets/add_to_cart_sheet.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final List<_OfferInfo> _offers = const [
    _OfferInfo(icon: '💳', description: '10% off with HDFC Bank cards'),
    _OfferInfo(icon: '🎟️', description: 'Use code KITCH15 for extra ₹50 off'),
  ];

  final List<String> _highlights = const [
    'Dynamic Island for real-time alerts and live activities',
    '6.1-inch Super Retina XDR Display with incredible color accuracy',
    '48MP Main Camera with 2x Telephoto for stunning photos & portraits',
    'A16 Bionic Chip for lightning-fast performance and gaming',
    'Durable Color-Infused Glass and Aluminum Design',
    'USB-C Charging Port – charge your iPhone, iPad, and Mac with the same cable',
    'Up to 20 hours of video playback with optimized battery life',
  ];

  final List<_ShopItem> _shopItems = const [
    _ShopItem(
      title: 'Pigeon Electric Kettle – 1.5L',
      price: '₹749',
      badge: 'Free shipping',
      imageAsset: 'assets/images/deals/deals_household_products.png',
    ),
    _ShopItem(
      title: 'OnePlus Nord CE 3 Lite',
      price: '₹18,999',
      badge: 'Free shipping',
      imageAsset: 'assets/images/featured/product_iphone15.png',
    ),
    _ShopItem(
      title: 'Milton 3-Tier Tiffin Box',
      price: '₹399',
      badge: 'Free shipping',
      imageAsset: 'assets/images/deals/deals_fresh_fruits.png',
    ),
    _ShopItem(
      title: 'Wonderchef Knife Set',
      price: '₹899',
      badge: 'Free shipping',
      imageAsset: 'assets/images/deals/deals_fresh_fruits2.png',
    ),
  ];

  int _currentImage = 0;
  int _quantity = 1;
  bool _isFavorite = false;

  Map<String, dynamic>? _getProductData() {
    final state = GoRouterState.of(context);
    final extra = state.extra;
    if (extra is Map<String, dynamic>) {
      return extra;
    }
    return null;
  }

  List<String> _getCarouselImages() {
    final data = _getProductData();
    if (data != null && data['images'] != null) {
      final images = data['images'] as List<dynamic>;
      return images.map((e) => e.toString()).toList();
    }
    return const [
      'assets/images/featured/product_iphone15.png',
      'assets/images/featured/product_airpods_pro.png',
      'assets/images/featured/product_sony_dslr.png',
    ];
  }

  String _getProductName() {
    final data = _getProductData();
    return data?['name'] as String? ?? 'iPhone 15 – 128GB (Blue)';
  }

  String _getProductPrice() {
    final data = _getProductData();
    return data?['price'] as String? ?? '₹74,999';
  }

  String? _getOriginalPrice() {
    final data = _getProductData();
    return data?['originalPrice'] as String?;
  }

  String? _getProductBadge() {
    final data = _getProductData();
    return data?['badge'] as String?;
  }

  String _getProductUnit() {
    final data = _getProductData();
    return data?['unit'] as String? ?? 'KG';
  }

  bool _isProduct() {
    final data = _getProductData();
    return data?['isProduct'] == true;
  }

  void _incrementQuantity() {
    setState(() {
      _quantity += 1;
    });
  }

  void _decrementQuantity() {
    if (_quantity > 1) {
      setState(() {
        _quantity -= 1;
      });
    }
  }

  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildImageCarousel(context),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 20.h),
                          _buildTitleSection(),
                          SizedBox(height: 20.h),
                          _buildOfferSection(),
                          SizedBox(height: 20.h),
                          _buildQuantitySelector(),
                          SizedBox(height: 20.h),
                          _buildPrimaryActions(context),
                          SizedBox(height: 24.h),
                          _buildHighlightsSection(),

                          SizedBox(height: 28.h),
                          _buildAboutShopSection(),
                          SizedBox(height: 20.h),
                          _buildMoreFromShopSection(),
                          SizedBox(height: 28.h),
                          _buildReviewsSection(),
                        ],
                      ),
                    ),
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

  Widget _buildImageCarousel(BuildContext context) {
    final carouselImages = _getCarouselImages();
    return SizedBox(
      height: 299.h,
      child: Stack(
        children: [
          Container(
            margin: EdgeInsets.symmetric(horizontal: 0.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(24.r),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(24.r),
              ),
              child: PageView.builder(
                itemCount: carouselImages.length,
                onPageChanged: (page) {
                  setState(() {
                    _currentImage = page;
                  });
                },
                itemBuilder: (context, index) {
                  return Container(
                    color: Colors.white,
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.w,
                      vertical: 24.h,
                    ),
                    child: Image.asset(
                      carouselImages[index],
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[200],
                          child: Icon(
                            Icons.image_outlined,
                            size: 60.w,
                            color: Colors.grey,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            top: 20.h,
            left: 10.w,
            child: _buildCircleIcon(
              icon: Icons.arrow_back_ios_new_rounded,
              onTap: () => context.pop(),
            ),
          ),
          Positioned(
            top: 20.h,
            right: 10.w,
            child: Row(
              children: [
                _buildCircleIcon(icon: Icons.share, onTap: () {}),
                SizedBox(width: 12.w),
                _buildCircleIcon(
                  icon: _isFavorite ? Icons.favorite : Icons.favorite_border,
                  onTap: _toggleFavorite,
                  iconColor: _isFavorite ? Colors.red : AppColors.lightBlack,
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 23.5.h,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _getCarouselImages().length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: EdgeInsets.symmetric(horizontal: 3.w),
                  height: 4.w,
                  width: _currentImage == index ? 18.w : 4.w,
                  decoration: BoxDecoration(
                    color: _currentImage == index
                        ? AppColors.lightBlack
                        : Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircleIcon({
    required IconData icon,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 20.w,
        width: 20.w,
        decoration: const BoxDecoration(color: Colors.transparent),
        child: Icon(icon, size: 20.w, color: iconColor ?? AppColors.lightBlack),
      ),
    );
  }

  Widget _buildTitleSection() {
    final productName = _getProductName();
    final productPrice = _getProductPrice();
    final originalPrice = _getOriginalPrice();
    final productBadge = _getProductBadge();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          productName,
          style: AppTypography.h3.copyWith(
            fontSize: 17.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.lightBlack,
          ),
        ),
        if (productBadge != null) ...[
          SizedBox(height: 8.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppColors.promotionGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              productBadge,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.promotionGreen,
              ),
            ),
          ),
        ],
        SizedBox(height: 8.h),
        Text(
          'Experience the power, precision, and elegance of the all-new $productName. Designed to impress, this device introduces the Dynamic Island — a magical new way to interact with real-time updates like calls, alerts, and live activities.',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 14.sp,
            fontStyle: FontStyle.italic,
            color: const Color(0xFF959595),
            height: 1.2,
          ),
        ),
        SizedBox(height: 0.h),
        Row(
          children: [
            if (originalPrice != null) ...[
              Text(
                '(MRP ₹$originalPrice)',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF888888),
                  decoration: TextDecoration.lineThrough,
                  decorationColor: const Color(0xFF888888),
                ),
              ),
              SizedBox(width: 3.w),
            ],
            Text(
              'Price: $productPrice ',
              style: AppTypography.h3.copyWith(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.lightBlack,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOfferSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '🛒 Available Offers:',
          style: AppTypography.h3.copyWith(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(height: 8.h),
        ..._offers.map(
          (offer) => Padding(
            padding: EdgeInsets.only(bottom: 4.h),
            child: Text(
              '${offer.icon} ${offer.description}',
              style: AppTypography.h3.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.lightBlack,
                height: 1.2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuantitySelector() {
    return Row(
      children: [
        Text(
          'Quantity',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(width: 15.w),
        Container(
          width: 89.w,
          height: 26.h,
          decoration: BoxDecoration(
            color: const Color(0xFF929292),
            borderRadius: BorderRadius.circular(26.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: _decrementQuantity,
                child: Container(
                  width: 18.7.w,
                  height: 18.7.w,
                  margin: EdgeInsets.only(left: 7.w),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.remove,
                    size: 12.w,
                    color: AppColors.lightBlack,
                  ),
                ),
              ),
              Text(
                '$_quantity',
                style: AppTypography.h3.copyWith(
                  fontSize: 13.6.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              GestureDetector(
                onTap: _incrementQuantity,
                child: Container(
                  width: 18.7.w,
                  height: 18.7.w,
                  margin: EdgeInsets.only(right: 7.w),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.add,
                    size: 12.w,
                    color: AppColors.lightBlack,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPrimaryActions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(45.r),
              ),
              padding: EdgeInsets.symmetric(vertical: 10.h),
              elevation: 0,
            ),
            onPressed: () {
              showProductAddToCartSheet(
                context: context,
                price: _getProductPrice(),
                unit: _getProductUnit(),
                isProduct: _isProduct(),
              );
            },
            child: Text(
              'Add to Cart',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 13.6.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
        SizedBox(width: 15.w),
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.promotionGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(45.r),
              ),
              padding: EdgeInsets.symmetric(vertical: 10.h),
              elevation: 0,
            ),
            onPressed: () {
              final isProduct = _isProduct();
              if (isProduct) {
                context.push('${AppRoutes.yourCart}?isProduct=true');
              } else {
                context.push('${AppRoutes.yourCart}?isGrocery=true');
              }
            },
            child: Text(
              'Buy Now',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 13.6.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHighlightsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Product Highlights :',
          style: AppTypography.h3.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(height: 5.h),
        Padding(
          padding: EdgeInsets.only(left: 21.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _highlights.map((highlight) {
              return Padding(
                padding: EdgeInsets.only(bottom: 0.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 4.w,
                      height: 4.w,
                      margin: EdgeInsets.only(top: 10.h, right: 8.w),
                      decoration: const BoxDecoration(
                        color: AppColors.lightBlack,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        highlight,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 13.sp,
                          color: const Color(0xFF747474),
                          height: 2.0,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewsSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 11.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: Text(
                    '💬 Customer Ratings & Reviews',
                    style: AppTypography.h2.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.lightBlack,
                    ),
                  ),
                ),
                SizedBox(height: 9.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Blazing fast and stunning design',
                        style: AppTypography.h5.copyWith(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.lightBlack,
                        ),
                      ),
                      SizedBox(height: 7.h),
                      Text(
                        'Upgraded from iPhone 12 – the Dynamic Island and 48MP camera are game-changers. Blue color looks elegant and premium!',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 12.5.sp,
                          color: const Color(0xFFA9A1A1),
                          height: 1.48,
                        ),
                      ),
                      SizedBox(height: 0.h),
                      Text(
                        '— Rohit S., Bengaluru',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 15.sp,
                          color: AppColors.lightBlack,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 0.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 10.h),
                Center(
                  child: Text(
                    '📸 View 20+ user images',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF555555),
                      height: 1.48,
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                Center(
                  child: SizedBox(
                    width: 280.w,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandRed,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9.r),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                        elevation: 0,
                      ),
                      onPressed: () {},
                      child: Text(
                        '⭐ Write a Review',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          height: 1.48,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutShopSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About this shop',
          style: AppTypography.h2.copyWith(
            fontSize: 13.6.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(height: 22.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 110.w,
              height: 64.5.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: Image.asset(
                  'assets/images/shopping/shop_logo.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[200],
                      child: Icon(Icons.store, size: 40.w, color: Colors.grey),
                    );
                  },
                ),
              ),
            ),
            SizedBox(width: 11.5.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Online Shopping',
                    style: AppTypography.h2.copyWith(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.lightBlack,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Row(
                        children: [
                          Text(
                            '4.2',
                            style: AppTypography.h6.copyWith(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Icon(Icons.star, size: 14.w, color: Colors.amber),
                        ],
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        '16.2K+',
                        style: AppTypography.h6.copyWith(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                      ),
                      Text(
                        ' Sold',
                        style: AppTypography.h6.copyWith(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.lightBlack.withOpacity(0.6),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        '800+',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                      ),
                      Text(
                        ' Followers',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.lightBlack.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildShopStat('81%', 'Positive feedback'),
            _buildShopStat('48%', 'Ships within 48h'),
            _buildShopStat('100%', '24h response rate'),
          ],
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            Expanded(
              flex: 1,
              child: _buildShopActionButton(
                icon: Icons.message,
                label: 'Message',
                onTap: () {
                  context.push(AppRoutes.messageDetail);
                },
              ),
            ),
            SizedBox(width: 6.w),
            Expanded(
              flex: 2,
              child: _buildShopActionButton(
                icon: null,
                label: 'Follow',
                onTap: () {},
              ),
            ),
            SizedBox(width: 6.w),
            Expanded(
              flex: 2,
              child: _buildShopActionButton(
                icon: null,
                label: 'View Shop',
                onTap: () {
                  context.push(AppRoutes.shop);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildShopStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.h5.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            fontSize: 10.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.lightBlack.withOpacity(0.6),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildShopActionButton({
    IconData? icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 28.5.h,
        decoration: BoxDecoration(
          color: const Color(0xFFD9D9D9),
          borderRadius: BorderRadius.circular(40.r),
        ),
        child: icon != null
            ? Center(
                child: Icon(icon, size: 25.w, color: AppColors.lightBlack),
              )
            : Center(
                child: Text(
                  label,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.lightBlack,
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildMoreFromShopSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'More from this shop',
              style: AppTypography.h1.copyWith(
                fontSize: 15.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.lightBlack,
              ),
            ),
            GestureDetector(
              onTap: () {
                context.push(AppRoutes.shop);
              },
              child: Icon(
                Icons.arrow_forward_ios,
                size: 12.w,
                color: AppColors.lightBlack,
              ),
            ),
          ],
        ),
        SizedBox(height: 29.h),
        SizedBox(
          height: 180.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _shopItems.length,
            separatorBuilder: (_, __) => SizedBox(width: 8.w),
            itemBuilder: (context, index) {
              final item = _shopItems[index];
              return Container(
                width: 128.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F7F7),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16.r),
                      ),
                      child: Container(
                        height: 88.h,
                        color: Colors.white,
                        alignment: Alignment.center,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 6.h,
                          ),
                          child: Image.asset(
                            item.imageAsset,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(12.w, 6.h, 12.w, 6.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 10.sp,
                              color: AppColors.lightBlack,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            item.price,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                          ),
                          SizedBox(height: 3.h),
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
                              item.badge,
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 8.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.promotionGreen,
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
}

class _OfferInfo {
  const _OfferInfo({required this.icon, required this.description});

  final String icon;
  final String description;
}

class _ShopItem {
  const _ShopItem({
    required this.title,
    required this.price,
    required this.badge,
    required this.imageAsset,
  });

  final String title;
  final String price;
  final String badge;
  final String imageAsset;
}
