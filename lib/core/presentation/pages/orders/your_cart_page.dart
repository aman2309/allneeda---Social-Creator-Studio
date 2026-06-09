import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/food/widgets/add_to_cart_sheet.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/pickup_confirmation_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/dialogs/order_now_dialog.dart';
import 'package:mr_amani_customer_app/core/widgets/error/error_widget.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/loading_indicator.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/features/food/presentation/providers/cart_provider.dart';
import 'package:provider/provider.dart';

/// Cart page shown after tapping Re-Order, matching Figma design.
class YourCartPage extends StatefulWidget {
  const YourCartPage({
    super.key,
    this.isGrocery = false,
    this.isProduct = false,
  });

  final bool isGrocery;
  final bool isProduct;

  @override
  State<YourCartPage> createState() => _YourCartPageState();
}

class _YourCartPageState extends State<YourCartPage> {
  late CartProvider _cartProvider;

  @override
  void initState() {
    super.initState();
    _cartProvider = di.sl<CartProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cartProvider.loadCartItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _cartProvider,
      child: Builder(
        builder: (context) {
          if (widget.isProduct) {
            return _buildProductCart(context, isProduct: true);
          }
          if (widget.isGrocery) {
            return _buildProductCart(context, isProduct: false);
          }
          return _buildFoodCart(context);
        },
      ),
    );
  }

  Widget _buildProductCart(BuildContext context, {required bool isProduct}) {
    final l10n = AppLocalizations.of(context);
    final title = l10n?.translate('yourCartTitle') ?? 'Your Cart';
    final totalLabel = l10n?.translate('yourCartTotal') ?? 'Total Amount:';
    final checkoutLabel = l10n?.translate('yourCartCheckout') ?? 'Checkout';
    final ourPicksLabel = 'Our Picks for You';
    final addToCartLabel =
        l10n?.translate('yourCartAddToCart') ?? 'Add To Cart';

    return Consumer<CartProvider>(
      builder: (context, cartProvider, _) {
        // Show loading state
        if (cartProvider.isLoading) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: const Center(child: LoadingIndicator()),
          );
        }

        // Show error state
        if (cartProvider.error != null) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: AppErrorWidget(
              failure: cartProvider.error!,
              onRetry: () => cartProvider.loadCartItems(),
            ),
          );
        }

        // Filter carts by cartType
        final cartType = isProduct ? 'ShopingDeal' : 'Grocery';
        final filteredCarts = cartProvider.carts
            .where((cart) => cart.cartType == cartType)
            .toList();

        // Get all items from filtered carts
        final allItems = filteredCarts.expand((cart) => cart.products).toList();

        // Calculate total price
        final totalPrice = allItems.fold<double>(
          0.0,
          (sum, item) =>
              sum + ((item.price - item.discountPrice) * item.quantity),
        );

        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Column(
              children: [
                ServicesAppBar(useSliver: false),
                SizedBox(height: 10.h),
                Padding(
                  padding: EdgeInsets.fromLTRB(23.w, 0, 0, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: SizedBox(
                          width: 26.w,
                          height: 26.w,
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 20.w,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        title,
                        style: AppTypography.h3.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 17.h),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 7.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (allItems.isEmpty)
                          Center(
                            child: Padding(
                              padding: EdgeInsets.all(40.w),
                              child: Text(
                                'Your cart is empty',
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 16.sp,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          )
                        else
                          ...allItems.asMap().entries.map((entry) {
                            final index = entry.key;
                            final item = entry.value;
                            final cart = filteredCarts.firstWhere(
                              (c) => c.products.contains(item),
                            );

                            // Get item details
                            final itemName =
                                item.itemDetails?.name ?? 'Unknown Item';
                            final itemImage = item.itemDetails?.itemImage ?? '';
                            final itemDescription =
                                item.itemDetails?.description ?? '';
                            final itemPrice = item.price - item.discountPrice;
                            final formattedPrice =
                                '₹ ${itemPrice.toStringAsFixed(2)}';
                            final size =
                                '${item.size} ${item.itemDetails?.unit ?? 'piece'}';

                            return Column(
                              children: [
                                _ProductCartItemCard(
                                  imagePath: itemImage,
                                  title: itemName,
                                  subtitle: itemDescription,
                                  size: size,
                                  price: formattedPrice,
                                  quantity: item.quantity,
                                  onIncrement: () {
                                    if (cart.cartId != null) {
                                      cartProvider.updateCartItemQuantity(
                                        cartId: cart.cartId!,
                                        itemId: item.itemId,
                                        newQuantity: item.quantity + 1,
                                        serviceId: cart.serviceId,
                                      );
                                    }
                                  },
                                  onDecrement: () {
                                    if (cart.cartId != null) {
                                      cartProvider.updateCartItemQuantity(
                                        cartId: cart.cartId!,
                                        itemId: item.itemId,
                                        newQuantity: item.quantity - 1,
                                        serviceId: cart.serviceId,
                                      );
                                    }
                                  },
                                ),
                                if (index < allItems.length - 1) ...[
                                  SizedBox(height: 17.h),
                                  _DottedDivider(),
                                  SizedBox(height: 17.h),
                                ],
                              ],
                            );
                          }),
                        SizedBox(height: 17.h),
                        _DottedDivider(),
                        SizedBox(height: 17.h),
                        Padding(
                          padding: EdgeInsets.only(left: 11.w),
                          child: Text(
                            ourPicksLabel,
                            style: AppTypography.h6.copyWith(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        SizedBox(height: 7.86.h),
                        SizedBox(
                          height: 141.75.h,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.symmetric(horizontal: 3.49.w),
                            itemBuilder: (context, index) {
                              final item = isProduct
                                  ? _productPicksItemsForProducts[index]
                                  : _productPicksItems[index];
                              return _ProductPickCard(
                                imagePath: item.imagePath,
                                title: item.title,
                                price: item.price,
                                buttonLabel: addToCartLabel,
                              );
                            },
                            separatorBuilder: (_, __) =>
                                SizedBox(width: 7.86.w),
                            itemCount: isProduct
                                ? _productPicksItemsForProducts.length
                                : _productPicksItems.length,
                          ),
                        ),
                        SizedBox(height: 24.h),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  height: 62.h,
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  decoration: BoxDecoration(color: const Color(0xFFF1F1F1)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Text(
                              totalLabel,
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF303030),
                              ),
                            ),
                            SizedBox(width: 7.w),
                            Flexible(
                              child: Text(
                                '₹ ${totalPrice.toStringAsFixed(2)}',
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        width: 158.w,
                        height: 44.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(
                            color: const Color(0xFF00B545),
                            width: 1.w,
                          ),
                          borderRadius: BorderRadius.circular(12.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.13),
                              blurRadius: 4.r,
                              offset: Offset(0, 4.h),
                            ),
                          ],
                        ),
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            elevation: 0,
                            shadowColor: Colors.transparent,
                          ),
                          onPressed: () {
                            PickupConfirmationBottomSheet.show(
                              context,
                              totalAmount: totalPrice.toInt(),
                              isGrocery: widget.isGrocery,
                              isProduct: widget.isProduct,
                              onConfirmOrder: () {
                                // Handle order confirmation
                              },
                            );
                          },
                          icon: Icon(
                            Icons.shopping_cart_checkout,
                            color: const Color(0xFF00B545),
                            size: 21.w,
                          ),
                          label: Text(
                            checkoutLabel,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF00B545),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: BottomNavBar(
            currentIndex: 0,
            onTap: (index) {
              context.push(AppRoutes.mainNavigation);
            },
          ),
        );
      },
    );
  }

  Widget _buildFoodCart(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = l10n?.translate('yourCartTitle') ?? 'Your Cart';
    final totalLabel = l10n?.translate('yourCartTotal') ?? 'Total Amount:';
    final checkoutLabel = l10n?.translate('yourCartCheckout') ?? 'Checkout';
    final recentlyOrderedLabel =
        l10n?.translate('yourCartRecentlyOrdered') ?? 'Recently Ordered';
    final addToCartLabel =
        l10n?.translate('yourCartAddToCart') ?? 'Add To Cart';

    return Consumer<CartProvider>(
      builder: (context, cartProvider, _) {
        final cartItems = cartProvider.allCartItems;
        final totalPrice = cartProvider.totalPrice;
        final isLoading = cartProvider.isLoading;
        final error = cartProvider.error;

        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Column(
              children: [
                ServicesAppBar(useSliver: false),
                SizedBox(height: 17.h),
                Padding(
                  padding: EdgeInsets.fromLTRB(23.w, 0, 0, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: SizedBox(
                          width: 26.w,
                          height: 26.w,
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 20.w,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        title,
                        style: AppTypography.h3.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 17.h),
                Expanded(
                  child: isLoading
                      ? const Center(child: ThemedLoader())
                      : error != null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Error loading cart',
                                style: AppTypography.bodyMedium,
                              ),
                              SizedBox(height: 8.h),
                              ElevatedButton(
                                onPressed: () =>
                                    cartProvider.refreshCartItems(),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        )
                      : cartItems.isEmpty
                      ? const Center(child: Text('Your cart is empty'))
                      : RefreshIndicator(
                          onRefresh: () => cartProvider.refreshCartItems(),
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(horizontal: 7.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ...() {
                                  int overallIndex = 0;
                                  final totalItems =
                                      cartProvider.allCartItems.length;
                                  return cartProvider.carts.expand((cart) {
                                    return cart.products.map((item) {
                                      final itemDetails = item.itemDetails;
                                      final currentIndex = overallIndex++;

                                      return Column(
                                        children: [
                                          _CartItemCard(
                                            imagePath:
                                                itemDetails?.itemImage ??
                                                'assets/images/food/cart_chicken_burger.png',
                                            title:
                                                itemDetails?.name ??
                                                'Unknown Item',
                                            subtitle:
                                                itemDetails
                                                    ?.businessBranch
                                                    ?.firstName ??
                                                'Unknown Restaurant',
                                            price:
                                                '₹ ${(item.price - item.discountPrice).toStringAsFixed(2)}',
                                            quantity: item.quantity,
                                            onIncrement: () {
                                              if (cart.cartId != null) {
                                                cartProvider
                                                    .updateCartItemQuantity(
                                                      cartId: cart.cartId!,
                                                      itemId: item.itemId,
                                                      newQuantity:
                                                          item.quantity + 1,
                                                      serviceId: cart.serviceId,
                                                    );
                                              }
                                            },
                                            onDecrement: () {
                                              if (cart.cartId != null) {
                                                cartProvider
                                                    .updateCartItemQuantity(
                                                      cartId: cart.cartId!,
                                                      itemId: item.itemId,
                                                      newQuantity:
                                                          item.quantity - 1,
                                                      serviceId: cart.serviceId,
                                                    );
                                              }
                                            },
                                          ),
                                          if (currentIndex <
                                              totalItems - 1) ...[
                                            SizedBox(height: 17.h),
                                            _DottedDivider(),
                                            SizedBox(height: 17.h),
                                          ],
                                        ],
                                      );
                                    });
                                  });
                                }(),
                                SizedBox(height: 17.h),
                                _DottedDivider(),
                                SizedBox(height: 17.h),
                                Padding(
                                  padding: EdgeInsets.only(left: 11.w),
                                  child: Text(
                                    recentlyOrderedLabel,
                                    style: AppTypography.h6.copyWith(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 7.86.h),
                                SizedBox(
                                  height: 159.h,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.49.w,
                                    ),
                                    itemBuilder: (context, index) {
                                      final item = _recentItems[index];
                                      final width = index == 0 ? 130.w : 119.w;
                                      return _RecentItemCard(
                                        imagePath: item.imagePath,
                                        title: item.title,
                                        price: item.price,
                                        buttonLabel: addToCartLabel,
                                        width: width,
                                      );
                                    },
                                    separatorBuilder: (_, __) =>
                                        SizedBox(width: 7.86.w),
                                    itemCount: _recentItems.length,
                                  ),
                                ),
                                SizedBox(height: 24.h),
                              ],
                            ),
                          ),
                        ),
                ),
                Container(
                  width: double.infinity,
                  height: 62.h,
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  decoration: BoxDecoration(color: const Color(0xFFF1F1F1)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            // Text(
                            //   totalLabel,
                            //   style: AppTypography.bodyMedium.copyWith(
                            //     fontSize: 17.sp,
                            //     fontWeight: FontWeight.w600,
                            //     color: const Color(0xFF303030),
                            //   ),
                            // ),
                            // SizedBox(width: 5.w),
                            Flexible(
                              child: Text(
                                '₹ ${totalPrice.toStringAsFixed(2)}',
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        width: 158.w,
                        height: 44.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(
                            color: AppColors.brandRed,
                            width: 1.w,
                          ),
                          borderRadius: BorderRadius.circular(12.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.13),
                              blurRadius: 4.r,
                              offset: Offset(0, 4.h),
                            ),
                          ],
                        ),
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            elevation: 0,
                            shadowColor: Colors.transparent,
                          ),
                          onPressed: cartItems.isEmpty
                              ? null
                              : () {
                                  // Determine order type: "Catering" or "normal"
                                  // Check if any cart has catering-related orderType or cartType
                                  final isCatering = cartProvider.carts.any((
                                    cart,
                                  ) {
                                    final cartType =
                                        cart.cartType?.toLowerCase() ?? '';
                                    final orderType =
                                        cart.orderType?.toLowerCase() ?? '';
                                    return cartType.contains('catering') ||
                                        orderType.contains('catering');
                                  });
                                  final orderTypeString = isCatering
                                      ? 'Catering'
                                      : 'normal';

                                  // Determine cartType: "Restaurant" or "Grocery"
                                  // Check if any cart items are grocery items
                                  final isGrocery = cartItems.any(
                                    (item) => item.isGroceryItem == true,
                                  );
                                  // Or check if any cart has cartType "Grocery"
                                  final hasGroceryCart = cartProvider.carts.any(
                                    (cart) =>
                                        cart.cartType?.toLowerCase().contains(
                                          'grocery',
                                        ) ==
                                        true,
                                  );
                                  final cartType = (isGrocery || hasGroceryCart)
                                      ? 'Grocery'
                                      : 'Restaurant';

                                  OrderNowDialog.show(
                                    context,
                                    onPickupSelected: () {},
                                    onDeliverySelected: () {},
                                    products: cartItems,
                                    paymentMethodId:
                                        1, // TODO: Get from user selection
                                    deliveryAddressId:
                                        1, // TODO: Get from user selection
                                    applyDiscountId:
                                        null, // TODO: Get from applied discount if any
                                    orderTypeString: orderTypeString,
                                    cartType: cartType,
                                  );
                                },
                          icon: Icon(
                            Icons.shopping_cart_checkout,
                            color: AppColors.brandRed,
                            size: 21.w,
                          ),
                          label: Text(
                            checkoutLabel,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.brandRed,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: BottomNavBar(
            currentIndex: 0,
            onTap: (index) {
              context.push(AppRoutes.mainNavigation);
            },
          ),
        );
      },
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    required this.imagePath,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.quantity,
    this.onIncrement,
    this.onDecrement,
  });

  final String imagePath;
  final String title;
  final String subtitle;
  final String price;
  final int quantity;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE3E3E3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.09),
            blurRadius: 9.8.r,
            offset: Offset(0, 0),
          ),
        ],
      ),
      padding: EdgeInsets.all(7.w),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: _buildImage(imagePath, width: 121.w, height: 104.h),
          ),
          SizedBox(width: 7.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    title,
                    style: AppTypography.h5.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                ),
                SizedBox(height: 5.h),
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF878787),
                    ),
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  price,
                  style: AppTypography.h5.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 89.w,
                      height: 26.h,
                      decoration: BoxDecoration(
                        color: AppColors.brandRed,
                        borderRadius: BorderRadius.circular(26.r),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          GestureDetector(
                            onTap: onDecrement,
                            child: Container(
                              width: 18.72.w,
                              height: 18.72.w,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.remove,
                                color: AppColors.brandRed,
                                size: 12.w,
                              ),
                            ),
                          ),
                          Text(
                            quantity.toString(),
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          GestureDetector(
                            onTap: onIncrement,
                            child: Container(
                              width: 18.72.w,
                              height: 18.72.w,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.add,
                                color: AppColors.brandRed,
                                size: 12.w,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DottedDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _DottedLinePainter(), size: Size(361.w, 1.h));
  }
}

class _DottedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE0E0E0)
      ..strokeWidth = 1.w;

    const dashWidth = 5.0;
    const dashSpace = 3.0;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset(startX + dashWidth, size.height / 2),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RecentItem {
  const _RecentItem({
    required this.imagePath,
    required this.title,
    required this.price,
  });

  final String imagePath;
  final String title;
  final String price;
}

const _recentItems = [
  _RecentItem(
    imagePath: 'assets/images/food/cart_vanilla_milkshake.png',
    title: 'Vanilla Mik Shake',
    price: 'Price: ₹180',
  ),
  _RecentItem(
    imagePath: 'assets/images/food/cart_rainbow_cake.png',
    title: 'Rainbow Cake',
    price: 'Price: ₹85 / Slice',
  ),
];

class _RecentItemCard extends StatelessWidget {
  const _RecentItemCard({
    required this.imagePath,
    required this.title,
    required this.price,
    required this.buttonLabel,
    required this.width,
  });

  final String imagePath;
  final String title;
  final String price;
  final String buttonLabel;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 159.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11.9.r),
        border: Border.all(color: const Color(0xFFDBDBDB), width: 0.85.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 3.4.r,
            offset: Offset(0, 0),
          ),
        ],
      ),
      padding: EdgeInsets.all(3.49.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16.15.r),
            child: _buildImage(imagePath, width: 74.w, height: 72.9.h),
          ),
          SizedBox(height: 4.37.h),
          Text(
            title,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 0.87.h),
          Text(
            price,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFFA2A2A2),
              letterSpacing: -0.17,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4.37.h),
          SizedBox(
            width: double.infinity,
            height: 28.h,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: 7.66.w,
                  vertical: 7.66.h,
                ),
                side: BorderSide(color: AppColors.brandRed, width: 0.79.w),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6.11.r),
                ),
              ),
              onPressed: () {},
              child: Text(
                buttonLabel,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 8.73.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandRed,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductCartItemCard extends StatelessWidget {
  const _ProductCartItemCard({
    required this.imagePath,
    required this.title,
    required this.subtitle,
    required this.size,
    required this.price,
    required this.quantity,
    this.onIncrement,
    this.onDecrement,
  });

  final String imagePath;
  final String title;
  final String subtitle;
  final String size;
  final String price;
  final int quantity;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE3E3E3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.09),
            blurRadius: 9.8.r,
            offset: Offset(0, 0),
          ),
        ],
      ),
      padding: EdgeInsets.all(7.w),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: _buildImage(imagePath, width: 121.w, height: 104.h),
          ),
          SizedBox(width: 7.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: AppTypography.h5.copyWith(
                        fontSize: 13.6.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      subtitle,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 13.6.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF878787),
                      ),
                    ),
                    SizedBox(height: 5.h),
                    RichText(
                      text: TextSpan(
                        style: AppTypography.h5.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                        children: [
                          TextSpan(
                            text: '$size | ',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: const Color(0xFFA8A8A8),
                            ),
                          ),
                          TextSpan(text: price),
                        ],
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 89.w,
                      height: 26.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00B545),
                        borderRadius: BorderRadius.circular(26.r),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          GestureDetector(
                            onTap: onDecrement,
                            child: Container(
                              width: 18.72.w,
                              height: 18.72.w,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.remove,
                                color: const Color(0xFF00B545),
                                size: 12.w,
                              ),
                            ),
                          ),
                          Text(
                            quantity.toString(),
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 13.6.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          GestureDetector(
                            onTap: onIncrement,
                            child: Container(
                              width: 18.72.w,
                              height: 18.72.w,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.add,
                                color: const Color(0xFF00B545),
                                size: 12.w,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductPickItem {
  const _ProductPickItem({
    required this.imagePath,
    required this.title,
    required this.price,
  });

  final String imagePath;
  final String title;
  final String price;
}

const _productPicksItems = [
  _ProductPickItem(
    imagePath: 'assets/images/food/grocery_black_grapes.png',
    title: 'Black Grapes Seedless',
    price: 'Price: ₹95 / KG',
  ),
  _ProductPickItem(
    imagePath: 'assets/images/food/cart_lizol_lavender.png',
    title: 'Lizol\nLavender',
    price: 'Price: ₹139 / PC',
  ),
  _ProductPickItem(
    imagePath: 'assets/images/food/cart_brite_scrub_pad.png',
    title: 'Brite Scrub Pad (Pack of 3)',
    price: 'Price: ₹45 / PCK',
  ),
  _ProductPickItem(
    imagePath: 'assets/images/food/grocery_banana_yelakki.png',
    title: 'Banana – Yelakki',
    price: 'Price: ₹45 / KG',
  ),
];

const _productPicksItemsForProducts = [
  _ProductPickItem(
    imagePath: 'assets/images/shopping/milton_tiffin_box.png',
    title: 'Milton 3-Tier Tiffin Box',
    price: 'Price: ₹399 / PC',
  ),
  _ProductPickItem(
    imagePath: 'assets/images/shopping/pigeon_electric_kettle.png',
    title: 'Pigeon Electric Kettle',
    price: 'Price: ₹749 / PC',
  ),
  _ProductPickItem(
    imagePath: 'assets/images/shopping/scotch_brite_scrubber.png',
    title: 'Scotch-Brite Scrubber',
    price: 'Price: ₹149 / PC',
  ),
  _ProductPickItem(
    imagePath: 'assets/images/shopping/cello_spice_box.png',
    title: 'Cello Spice Box Set',
    price: 'Price: ₹649 / PC',
  ),
];

class _ProductPickCard extends StatelessWidget {
  const _ProductPickCard({
    required this.imagePath,
    required this.title,
    required this.price,
    required this.buttonLabel,
  });

  final String imagePath;
  final String title;
  final String price;
  final String buttonLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 104.35.w,
      height: 141.75.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11.85.r),
        border: Border.all(color: const Color(0xFFDBDBDB), width: 0.85.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 3.39.r,
            offset: Offset(0, 0),
          ),
        ],
      ),
      padding: EdgeInsets.all(3.48.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16.08.r),
            child: _buildImage(imagePath, width: 73.05.w, height: 45.22.h),
          ),
          SizedBox(height: 4.35.h),
          Text(
            title,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 0.87.h),
          Text(
            price,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFFA2A2A2),
              letterSpacing: -0.17,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4.35.h),
          SizedBox(
            width: double.infinity,
            height: 24.35.h,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: 7.62.w,
                  vertical: 7.62.h,
                ),
                side: BorderSide(color: const Color(0xFF00B545), width: 0.78.w),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6.09.r),
                ),
              ),
              onPressed: () {},
              child: Text(
                buttonLabel,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 8.7.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF00B545),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeKitchenProduct {
  const _HomeKitchenProduct({
    required this.imagePath,
    required this.title,
    required this.price,
    this.originalPrice,
    required this.features,
    required this.status,
  });

  final String imagePath;
  final String title;
  final String price;
  final String? originalPrice;
  final String features;
  final String status;
}

/// Helper function to build image widget that handles both network and asset images
Widget _buildImage(
  String imagePath, {
  required double width,
  required double height,
  BoxFit fit = BoxFit.cover,
}) {
  // Check if it's a network URL
  final isNetwork =
      imagePath.startsWith('http://') || imagePath.startsWith('https://');

  if (isNetwork) {
    return Image.network(
      imagePath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: width,
          height: height,
          color: Colors.grey[200],
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.image_not_supported,
                size: 32,
                color: Colors.grey[400],
              ),
              SizedBox(height: 4),
              Text(
                'Image not available',
                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: width,
          height: height,
          color: Colors.grey[200],
          child: Center(
            child: ThemedLoader(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                  : null,
            ),
          ),
        );
      },
    );
  } else {
    return Image.asset(
      imagePath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: width,
          height: height,
          color: Colors.grey[200],
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.image_not_supported,
                size: 32,
                color: Colors.grey[400],
              ),
              SizedBox(height: 4),
              Text(
                'Image not found',
                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}

const _homeKitchenProducts = [
  _HomeKitchenProduct(
    imagePath: 'assets/images/shopping/prestige_sandwich_maker_black.png',
    title: 'Prestige Sandwich Maker – 2 Slice (Black)',
    price: '₹1,199',
    originalPrice: '₹1,599',
    features: '🔌 700W | Non-stick grill plates',
    status: '🟢 In Stock | 🔥 Best Seller',
  ),
  _HomeKitchenProduct(
    imagePath: 'assets/images/shopping/wonderchef_knife_set.png',
    title: 'Wonderchef Knife Set with Wooden Block – 6 pcs',
    price: '₹899',
    features: '⚙️ Includes chef, bread, utility knives',
    status: 'Anti-slip handles | Popular Pick',
  ),
  _HomeKitchenProduct(
    imagePath: 'assets/images/shopping/milton_tiffin_box.png',
    title: 'Milton 3-Tier Tiffin Box – Stainless Steel',
    price: '₹399',
    features: '🎒 Leakproof | Insulated carry pouch',
    status: '🏫 Ideal for school & office',
  ),
  _HomeKitchenProduct(
    imagePath: 'assets/images/shopping/pigeon_electric_kettle.png',
    title: 'Pigeon Electric Kettle – 1.5L (Steel)',
    price: '₹749',
    originalPrice: '₹1,099',
    features: '🔌 Auto-shut off | 1500W | Cordless',
    status: 'Volume: Pack of 1 | Limited Time Deal',
  ),
  _HomeKitchenProduct(
    imagePath: 'assets/images/shopping/scotch_brite_scrubber.png',
    title: 'Scotch-Brite Bathroom Scrubber with Handle',
    price: '₹149',
    features: '🧽 Ergonomic design | Long-lasting sponge',
    status: '🟢 In Stock | Top Rated',
  ),
  _HomeKitchenProduct(
    imagePath: 'assets/images/shopping/cello_spice_box.png',
    title: 'Cello Spice Box Set – 8 Containers (Rotating Tray)',
    price: '₹649',
    features: '🧂 Transparent lids | BPA-free | 360° swivel',
    status: 'Brand: Cello | Great for masalas',
  ),
];

class _ProductListingCard extends StatelessWidget {
  const _ProductListingCard({required this.product});

  final _HomeKitchenProduct product;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13.6.r),
        border: Border.all(color: const Color(0xFFDBDBDB), width: 0.97.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 3.9.r,
            offset: Offset(0, 0),
          ),
        ],
      ),
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18.5.r),
                child: _buildImage(
                  product.imagePath,
                  width: 83.7.w,
                  height: 103.2.h,
                ),
              ),
              SizedBox(width: 7.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      style: AppTypography.h5.copyWith(
                        fontSize: 13.6.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF303030),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 1.9.h),
                    RichText(
                      text: TextSpan(
                        style: AppTypography.h5.copyWith(
                          fontSize: 15.6.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                        children: [
                          TextSpan(text: 'Price: ${product.price}'),
                          if (product.originalPrice != null) ...[
                            TextSpan(
                              text: ' (MRP ${product.originalPrice})',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF9A9A9A),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: 1.9.h),
                    Text(
                      product.features,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 11.7.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6C6C6C),
                      ),
                    ),
                    SizedBox(height: 1.9.h),
                    Text(
                      product.status,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 11.7.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6C6C6C),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 9.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: const Color(0xFF00B545),
                      width: 1.w,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(45.8.r),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 9.7.w,
                      vertical: 9.7.h,
                    ),
                    minimumSize: Size(0, 32.h),
                  ),
                  onPressed: () {
                    showProductAddToCartSheet(
                      context: context,
                      price: product.price,
                      unit: 'piece',
                      isProduct: true,
                    );
                  },
                  icon: Icon(
                    Icons.shopping_cart,
                    size: 17.5.w,
                    color: const Color(0xFF00B545),
                  ),
                  label: Text(
                    'Add To Cart',
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 11.7.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF00B545),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 9.7.w),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: const Color(0xFF00B545),
                      width: 1.w,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(45.8.r),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 9.7.w,
                      vertical: 9.7.h,
                    ),
                    minimumSize: Size(0, 32.h),
                  ),
                  onPressed: () {
                    // Handle add to favorite
                  },
                  icon: Icon(
                    Icons.favorite_border,
                    size: 17.5.w,
                    color: const Color(0xFF00B545),
                  ),
                  label: Text(
                    'Add To Favorite',
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 11.7.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF00B545),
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
