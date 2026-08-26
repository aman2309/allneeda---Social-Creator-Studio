import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_bottom_navigation_bar.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/cart_checkout_bottom_sheet.dart';

class SocialCartPage extends StatefulWidget {
  const SocialCartPage({super.key});

  @override
  State<SocialCartPage> createState() => _SocialCartPageState();
}

class _SocialCartPageState extends State<SocialCartPage> {
  int _currentNavIndex = 0;
  final List<CartItem> _cartItems = [
    CartItem(
      id: '1',
      imagePath: 'assets/images/social/cart_sandwich_maker.webp',
      title: 'Prestige Sandwich Maker – 2 Slice (Black)',
      description: '🔌 700W | Non-stick grill plates',
      price: '₹1,199',
      quantity: 1,
    ),
    CartItem(
      id: '2',
      imagePath: 'assets/images/social/cart_iphone.webp',
      title: 'iPhone 15 – 128GB (Blue)',
      description: 'Fresh from Himachal',
      price: '₹74,999',
      quantity: 1,
      priceDetails: '128GB | ₹74,999',
    ),
    CartItem(
      id: '3',
      imagePath: 'assets/images/social/cart_shirt.webp',
      title:
          'ANNA MONNA Women\'s Linen Blend Shirt | Casual Collared Button Down Shirt for Women | Solid Color Full Sleeve Oversized Fit | Summer Casual & Office Wear Top',
      description: 'Fresh from Himachal',
      price: '₹1,900',
      quantity: 1,
    ),
  ];

  final List<RecommendedProduct> _recommendedProducts = [
    RecommendedProduct(
      imagePath: 'assets/images/social/cart_kettle.webp',
      title: 'Pigeon Electric Kettle – 1.5L',
      price: '₹749',
    ),
    RecommendedProduct(
      imagePath: 'assets/images/social/cart_phone.webp',
      title: 'OnePlus Nord CE 3 Lite',
      price: '₹18,999',
    ),
    RecommendedProduct(
      imagePath: 'assets/images/social/cart_tiffin.webp',
      title: 'Milton 3-Tier Tiffin Box',
      price: '₹399',
    ),
    RecommendedProduct(
      imagePath: 'assets/images/social/cart_knife_set.webp',
      title: 'Wonderchef Knife Set',
      price: '₹899',
    ),
  ];

  double get _totalAmount {
    return _cartItems.fold(0.0, (sum, item) {
      final priceStr = item.price.replaceAll('₹', '').replaceAll(',', '');
      final price = double.tryParse(priceStr) ?? 0.0;
      return sum + (price * item.quantity);
    });
  }

  String get _formattedTotal {
    final total = _totalAmount.toInt();
    return '₹ ${total.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  String get _formattedAmountToBePaid {
    // Add tax (approximately 2.6%) to match the design: ₹76,998 -> ₹78,998
    // Using exact multiplier: 78998 / 76998 ≈ 1.02597
    final taxMultiplier = 78998 / 76998;
    final totalWithTax = (_totalAmount * taxMultiplier).round();
    return '₹ ${totalWithTax.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  void _updateQuantity(String itemId, int delta) {
    setState(() {
      final item = _cartItems.firstWhere((item) => item.id == itemId);
      final newQuantity = item.quantity + delta;
      if (newQuantity > 0) {
        item.quantity = newQuantity;
      } else {
        _cartItems.removeWhere((item) => item.id == itemId);
      }
    });
  }

  void _onCheckout() {
    CartCheckoutBottomSheet.show(
      context,
      totalAmount: _formattedTotal,
      amountToBePaid: _formattedAmountToBePaid,
      onEditAddress: () {
        // TODO: Navigate to address edit page
        Navigator.of(context).pop();
      },
      onApplyPromocode: () {
        // TODO: Apply promocode logic
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Promocode applied')));
      },
      onOrderNow: () {
        Navigator.of(context).pop();
        // TODO: Navigate to order confirmation page
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order placed successfully')),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SizedBox(height: 10.h),
            _Header(
              onBack: () => context.pop(),
              onSeeMore: () {
                context.push(AppRoutes.mainNavigation);
              },
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 6.h),
                    ..._cartItems.map(
                      (item) => _CartItemCard(
                        item: item,
                        onQuantityChange: (delta) =>
                            _updateQuantity(item.id, delta),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    _RecommendedSection(
                      products: _recommendedProducts,
                      onAddToCart: (product) {
                        // TODO: Add product to cart
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${product.title} added to cart'),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 100.h),
                  ],
                ),
              ),
            ),
            _CheckoutBar(totalAmount: _formattedTotal, onCheckout: _onCheckout),
            SocialBottomNavigationBar(
              currentIndex: _currentNavIndex,
              onItemTap: (index) {
                setState(() {
                  _currentNavIndex = index;
                });
                // TODO: Handle navigation
              },
              localizations: localizations,
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack, required this.onSeeMore});

  final VoidCallback onBack;
  final VoidCallback onSeeMore;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Center(
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 18.w,
                ),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            'Your Cart',
            style: AppTypography.h3.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: onSeeMore,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
                ),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                'See more',
                style: AppTypography.h3.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({required this.item, required this.onQuantityChange});

  final CartItem item;
  final ValueChanged<int> onQuantityChange;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.only(bottom: 17.h),
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: const Color(0xFF353536),
            border: Border.all(color: const Color(0xFFE3E3E3)),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 121.w,
                height: 104.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: Image.asset(item.imagePath, fit: BoxFit.cover),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 5.h),
                    Text(
                      item.title,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      item.description,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF878787),
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      item.priceDetails ?? item.price,
                      style: AppTypography.h3.copyWith(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _QuantitySelector(
              quantity: item.quantity,
              onDecrease: () => onQuantityChange(-1),
              onIncrease: () => onQuantityChange(1),
            ),
          ],
        ),
        SizedBox(height: 17.h),
        Container(
          height: 1.h,
          color: const Color(0xFF696969).withValues(alpha: 0.3),
        ),
        SizedBox(height: 17.h),
      ],
    );
  }
}

class _QuantitySelector extends StatelessWidget {
  const _QuantitySelector({
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
  });

  final int quantity;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 89.w,
      height: 26.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
        ),
        borderRadius: BorderRadius.circular(26.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: onDecrease,
            child: Container(
              width: 18.718.w,
              height: 18.718.w,
              margin: EdgeInsets.only(left: 7.w),
              decoration: const BoxDecoration(
                color: Color(0xFF353536),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(Icons.remove, color: Colors.white, size: 12.w),
              ),
            ),
          ),
          Text(
            quantity.toString(),
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF353536),
            ),
          ),
          GestureDetector(
            onTap: onIncrease,
            child: Container(
              width: 18.718.w,
              height: 18.718.w,
              margin: EdgeInsets.only(right: 7.w),
              decoration: const BoxDecoration(
                color: Color(0xFF353536),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(Icons.add, color: Colors.white, size: 12.w),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendedSection extends StatelessWidget {
  const _RecommendedSection({
    required this.products,
    required this.onAddToCart,
  });

  final List<RecommendedProduct> products;
  final ValueChanged<RecommendedProduct> onAddToCart;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'You may also Like',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 7.802.h),
        SizedBox(
          height: 141.3.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return _RecommendedProductCard(
                product: product,
                onAddToCart: () => onAddToCart(product),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RecommendedProductCard extends StatelessWidget {
  const _RecommendedProductCard({
    required this.product,
    required this.onAddToCart,
  });

  final RecommendedProduct product;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 104.025.w,
      margin: EdgeInsets.only(right: 7.802.w),
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        border: Border.all(color: const Color(0xFFDBDBDB), width: 0.844.w),
        borderRadius: BorderRadius.circular(11.813.r),
      ),
      child: Column(
        children: [
          SizedBox(height: 8.67.h),
          Container(
            width: 72.817.w,
            height: 45.077.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.033.r),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.033.r),
              child: Image.asset(product.imagePath, fit: BoxFit.contain),
            ),
          ),
          SizedBox(height: 4.334.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 3.467.w),
            child: Column(
              children: [
                Text(
                  product.title,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 0.867.h),
                Text(
                  'Price: ${product.price}',
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF8E8E8E),
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 4.334.h),
                GestureDetector(
                  onTap: onAddToCart,
                  child: Container(
                    width: double.infinity,
                    height: 24.272.h,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.dashboardPink,
                          AppColors.dashboardOrange,
                        ],
                      ),
                      border: Border.all(color: Colors.white, width: 0.781.w),
                      borderRadius: BorderRadius.circular(6.068.r),
                    ),
                    child: Center(
                      child: Text(
                        'Add To Cart',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 8.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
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
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({required this.totalAmount, required this.onCheckout});

  final String totalAmount;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 62.h,
      color: const Color(0xFF353536),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                'Total Amount:',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 7.w),
              Text(
                totalAmount,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: onCheckout,
            child: Container(
              width: 147.w,
              height: 43.h,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
                ),
                border: Border.all(color: Colors.white, width: 1.w),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_checkout,
                    color: Colors.white,
                    size: 21.w,
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    'Checkout',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CartItem {
  CartItem({
    required this.id,
    required this.imagePath,
    required this.title,
    required this.description,
    required this.price,
    required this.quantity,
    this.priceDetails,
  });

  final String id;
  final String imagePath;
  final String title;
  final String description;
  final String price;
  int quantity;
  final String? priceDetails;
}

class RecommendedProduct {
  RecommendedProduct({
    required this.imagePath,
    required this.title,
    required this.price,
  });

  final String imagePath;
  final String title;
  final String price;
}
