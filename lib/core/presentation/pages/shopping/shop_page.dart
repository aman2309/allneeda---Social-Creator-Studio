import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/food/widgets/add_to_cart_sheet.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  final List<_FilterChip> _filters = const [
    _FilterChip(label: 'Ratings', hasDropdown: true, isActive: true),
    _FilterChip(label: 'Under 30 min', hasDropdown: false),
    _FilterChip(label: 'Price', hasDropdown: true),
    _FilterChip(label: 'HSA/FSA', hasDropdown: false),
    _FilterChip(label: 'Alcohol', hasDropdown: false),
    _FilterChip(label: 'Convenience', hasDropdown: false),
    _FilterChip(label: 'Grocery', hasDropdown: false),
  ];

  final List<_ProductItem> _products = const [
    _ProductItem(
      name: 'iPhone 15 – 128GB (Blue)',
      price: '₹74,999',
      originalPrice: '₹79,900',
      description: 'A16 Bionic | Dual Camera | iOS 17',
      status: '🟢 In Stock | 🔥 New Launch',
      imageAsset: 'assets/images/featured/product_iphone15.png',
    ),
    _ProductItem(
      name: 'Prestige Sandwich Maker – 2 Slice (Black)',
      price: '₹1,199',
      originalPrice: '₹1,599',
      description: '🔌 700W | Non-stick grill plates',
      status: '🟢 In Stock | 🔥 Best Seller',
      imageAsset: 'assets/images/deals/deals_household_products.png',
    ),
    _ProductItem(
      name: 'Samsung Galaxy S23 Ultra – 256GB (Black)',
      price: '₹1,09,999',
      originalPrice: null,
      description: '🧠 Snapdragon 8 Gen 2 | 200MP Camera',
      status: '🟢 In Stock | 🏷️ Up to ₹8,000 Cashback',
      imageAsset: 'assets/images/featured/product_sony_dslr.png',
    ),
    _ProductItem(
      name: 'OnePlus Nord CE 3 Lite – 128GB (Pastel Lime)',
      price: '₹18,999',
      originalPrice: '₹21,999',
      description: '🧠 Snapdragon 695 | 108MP Camera',
      status: '🟢 In Stock | 💸 Deal of the Day',
      imageAsset: 'assets/images/featured/product_iphone15.png',
    ),
    _ProductItem(
      name: 'Realme Buds T300 – ANC Earbuds',
      price: '₹2,299',
      originalPrice: null,
      description: '🎵 30 hrs Battery | 360° Audio',
      status: '🟣 Top Rated | ⚪ Colors: Black / White',
      imageAsset: 'assets/images/featured/product_airpods_pro.png',
    ),
    _ProductItem(
      name: 'Mi 10000mAh Power Bank 3i – Fast Charging',
      price: '₹999',
      originalPrice: '₹1,299',
      description: '🔋 18W Dual Output | Slim Metal Body',
      status: '🔵 Bestseller | 💸 Deal of the Day',
      imageAsset: 'assets/images/deals/deals_fresh_fruits.png',
    ),
    _ProductItem(
      name: 'Spigen Tough Armor Case – iPhone 14',
      price: '₹1,299',
      originalPrice: null,
      description: '⚙️ Shockproof, Magnetic Mount Compatible',
      status: '🛡️ Rugged Matte Black Finish',
      imageAsset: 'assets/images/deals/deals_fresh_fruits2.png',
    ),
    _ProductItem(
      name: 'MacBook Air 13" - M2 Chip (Midnight, 256GB SSD)',
      price: '₹1,04,900',
      originalPrice: '₹1,24,000',
      description: '💻 Ultra-light, fast performance',
      status: '🟢 In Stock | 🔥 Best Seller',
      imageAsset: 'assets/images/featured/product_iphone15.png',
    ),
    _ProductItem(
      name: 'iPad 10th Gen – 10.9" Wi-Fi 64GB (Blue)',
      price: '₹38,999',
      originalPrice: null,
      description: '🖥️ Vibrant display, multitasking support',
      status: 'Anti-slip handles | Popular Pick',
      imageAsset: 'assets/images/featured/product_airpods_pro.png',
    ),
    _ProductItem(
      name: 'Apple Watch Series 9 – GPS 41mm (Midnight)',
      price: '₹41,999',
      originalPrice: null,
      description: '⌚ Fitness tracking, heart rate monitor,',
      status: '🏫 Ideal for Health Tracking',
      imageAsset: 'assets/images/featured/product_sony_dslr.png',
    ),
    _ProductItem(
      name: 'AirPods Pro (2nd Gen) with USB-C Case',
      price: '₹24,900',
      originalPrice: null,
      description: '🎧 ActiveNoise Cancellation, Adaptive Audio',
      status: '🟢 In Stock | Top Rated',
      imageAsset: 'assets/images/featured/product_airpods_pro.png',
    ),
    _ProductItem(
      name: 'Apple Pencil (2nd Gen)',
      price: '₹16,490',
      originalPrice: null,
      description: '✏️ Perfect for drawing, note-taking,',
      status: 'Brand: Apple | Great for Tabs',
      imageAsset: 'assets/images/deals/deals_household_products.png',
    ),
    _ProductItem(
      name: 'Wonderchef Knife Set with Wooden Block – 6 pcs',
      price: '₹899',
      originalPrice: null,
      description: '⚙️ Includes chef, bread, utility knives',
      status: 'Anti-slip handles | Popular Pick',
      imageAsset: 'assets/images/deals/deals_fresh_fruits.png',
    ),
    _ProductItem(
      name: 'Milton 3-Tier Tiffin Box – Stainless Steel',
      price: '₹399',
      originalPrice: null,
      description: '🎒 Leakproof | Insulated carry pouch',
      status: '🏫 Ideal for school & office',
      imageAsset: 'assets/images/deals/deals_fresh_fruits2.png',
    ),
    _ProductItem(
      name: 'Pigeon Electric Kettle – 1.5L (Steel)',
      price: '₹749',
      originalPrice: '₹1,099',
      description: '🔌 Auto-shut off | 1500W | Cordless',
      status: 'Volume: Pack of 1 | Limited Time Deal',
      imageAsset: 'assets/images/deals/deals_household_products.png',
    ),
    _ProductItem(
      name: 'Scotch-Brite Bathroom Scrubber with Handle',
      price: '₹149',
      originalPrice: null,
      description: '🧽 Ergonomic design | Long-lasting sponge',
      status: '🟢 In Stock | Top Rated',
      imageAsset: 'assets/images/deals/deals_fresh_fruits.png',
    ),
    _ProductItem(
      name: 'Cello Spice Box Set – 8 Containers (Rotating Tray)',
      price: '₹649',
      originalPrice: null,
      description: '🧂 Transparent lids | BPA-free | 360° swivel',
      status: 'Brand: Cello | Great for masalas',
      imageAsset: 'assets/images/deals/deals_fresh_fruits2.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SizedBox.expand(
        child: Stack(
          children: [
            _buildHeader(context),
            Positioned(
              top: 126.h,
              left: 0,
              right: 0,
              bottom: 0,
              child: ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.r),
                  topRight: Radius.circular(20.r),
                ),
                child: Container(
                  color: Colors.white,
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      _buildShopInfoSection(),
                      _buildFilterChips(),
                      Flexible(child: _buildProductList()),
                    ],
                  ),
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
    return Stack(
      children: [
        Container(
          height: 150.h,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/shopping/shop_logo.png'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Container(height: 150.h, color: Colors.black.withOpacity(0.4)),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(18.w, 0.h, 18.w, 0),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 24.w,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 15.w),
                Text(
                  'Back',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildShopInfoSection() {
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 17.h, 12.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'About this shop',
                style: AppTypography.h2.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.lightBlack,
                ),
              ),
              Spacer(),
              Container(
                height: 28.5.h,
                width: 85.w,
                decoration: BoxDecoration(
                  color: AppColors.brandRed,
                  borderRadius: BorderRadius.circular(40.r),
                ),
                child: Center(
                  child: Text(
                    'Follow',
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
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
                        child: Icon(
                          Icons.store,
                          size: 40.w,
                          color: Colors.grey,
                        ),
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
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      // spacing: 8.w,
                      // runSpacing: 4.h,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '4.2',
                              style: AppTypography.h2.copyWith(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.lightBlack,
                              ),
                            ),
                            SizedBox(width: 2.w),
                            Icon(Icons.star, size: 14.w, color: Colors.amber),
                          ],
                        ),
                        SizedBox(width: 10.w),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '16.2K+',
                              style: AppTypography.h2.copyWith(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.lightBlack,
                              ),
                            ),
                            Text(
                              ' Sold',
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.lightBlack.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(width: 10.w),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '800+',
                              style: AppTypography.h2.copyWith(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.lightBlack,
                              ),
                            ),
                            Text(
                              ' Followers',
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.lightBlack.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      height: 30.h,
      padding: EdgeInsets.symmetric(horizontal: 6.5.w),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _filters.length,
        separatorBuilder: (_, __) => SizedBox(width: 7.w),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          return Container(
            padding: EdgeInsets.symmetric(horizontal: 17.w, vertical: 6.h),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF929292)),
              borderRadius: BorderRadius.circular(100.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (filter.label == 'Ratings') ...[
                  Icon(Icons.star, size: 12.w, color: const Color(0xFF303030)),
                  SizedBox(width: 6.w),
                ],
                if (filter.label == 'HSA/FSA') ...[
                  Icon(
                    Icons.credit_card,
                    size: 12.w,
                    color: const Color(0xFF303030),
                  ),
                  SizedBox(width: 6.w),
                ],
                Text(
                  filter.label,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF303030),
                  ),
                ),
                if (filter.hasDropdown) ...[
                  SizedBox(width: 10.w),
                  Transform.rotate(
                    angle: 1.5708,
                    child: Icon(
                      Icons.arrow_forward_ios,
                      size: 12.w,
                      color: const Color(0xFF303030),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductList() {
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 6.5.w, vertical: 10.h),
      itemCount: _products.length,
      separatorBuilder: (_, __) => SizedBox(height: 22.h),
      itemBuilder: (context, index) {
        final product = _products[index];
        return _buildProductCard(product);
      },
    );
  }

  Widget _buildProductCard(_ProductItem product) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.productDetail),
      child: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFDBDBDB), width: 0.973.w),
          borderRadius: BorderRadius.circular(13.6.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 3.9.r,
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
                  width: 83.7.w,
                  height: 103.2.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18.5.r),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18.5.r),
                    child: Image.asset(
                      product.imageAsset,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[200],
                          child: Icon(
                            Icons.image,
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
                    children: [
                      Text(
                        product.name,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF303030),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 2.h),
                      RichText(
                        text: TextSpan(
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                          children: [
                            TextSpan(text: 'Price: ${product.price} '),
                            if (product.originalPrice != null)
                              TextSpan(
                                text: '(MRP ${product.originalPrice})',
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF9A9A9A),
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        product.description,
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6C6C6C),
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        product.status,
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
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.shopping_cart,
                    label: 'Add To Cart',
                    onTap: () {
                      showProductAddToCartSheet(
                        context: context,
                        price: product.price,
                        unit: 'piece',
                      );
                    },
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: _buildActionButton(
                    icon: null,
                    label: 'Buy Now',
                    onTap: () {
                      context.push('${AppRoutes.yourCart}?isGrocery=true');
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    IconData? icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 32.h,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.promotionGreen),
          borderRadius: BorderRadius.circular(45.8.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 17.5.w, color: AppColors.promotionGreen),
              SizedBox(width: 9.7.w),
            ],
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

class _FilterChip {
  const _FilterChip({
    required this.label,
    required this.hasDropdown,
    this.isActive = false,
  });

  final String label;
  final bool hasDropdown;
  final bool isActive;
}

class _ProductItem {
  const _ProductItem({
    required this.name,
    required this.price,
    this.originalPrice,
    required this.description,
    required this.status,
    required this.imageAsset,
  });

  final String name;
  final String price;
  final String? originalPrice;
  final String description;
  final String status;
  final String imageAsset;
}
