import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../features/food/domain/entities/cart_item.dart';
import '../../../../features/food/domain/usecases/create_order.dart';
import '../../di/injection_container.dart' as di;
import '../../localization/app_localizations.dart';
import '../../navigation/app_routes.dart';
import '../../themes/app_typography.dart';
import '../../widgets/loaders/themed_loader.dart';

/// Dialog shown when user taps checkout, asking them to choose between pickup or delivery
class OrderNowDialog extends StatefulWidget {
  const OrderNowDialog({
    super.key,
    this.onPickupSelected,
    this.onDeliverySelected,
    this.rootContext,
    this.paymentMethodId = 1,
    this.deliveryAddressId = 1,
    this.applyDiscountId,
    required this.products,
    this.orderTypeString = '',
    this.cartType = 'Restaurant',
    this.transactionId,
  });

  final VoidCallback? onPickupSelected;
  final VoidCallback? onDeliverySelected;
  final BuildContext? rootContext;
  final int paymentMethodId;
  final int deliveryAddressId;
  final int? applyDiscountId;
  final List<CartItem> products; // Cart items to include in the order
  final String orderTypeString; // "Catering" or "normal"
  final String cartType; // "Restaurant" or "Grocery"
  final int? transactionId; // Optional transaction ID

  static Future<String?> show(
    BuildContext context, {
    VoidCallback? onPickupSelected,
    VoidCallback? onDeliverySelected,
    int paymentMethodId = 1,
    int deliveryAddressId = 1,
    int? applyDiscountId,
    required List<CartItem> products,
    String orderTypeString = '',
    String cartType = 'Restaurant',
    int? transactionId,
  }) {
    return showDialog<String>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (dialogContext) => OrderNowDialog(
        onPickupSelected: onPickupSelected,
        onDeliverySelected: onDeliverySelected,
        rootContext: context,
        paymentMethodId: paymentMethodId,
        deliveryAddressId: deliveryAddressId,
        applyDiscountId: applyDiscountId,
        products: products,
        orderTypeString: orderTypeString,
        cartType: cartType,
        transactionId: transactionId,
      ),
    );
  }

  @override
  State<OrderNowDialog> createState() => _OrderNowDialogState();
}

class _OrderNowDialogState extends State<OrderNowDialog> {
  bool _isCreatingOrder = false;

  Future<void> _createOrder(String orderType) async {
    // Don't proceed if products list is empty
    if (widget.products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cart is empty. Please add items to cart.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isCreatingOrder = true;
    });

    final createOrder = di.sl<CreateOrder>();
    final result = await createOrder(
      CreateOrderParams(
        paymentMethodId: widget.paymentMethodId,
        deliveryAddressId: widget.deliveryAddressId,
        orderType: orderType,
        products: widget.products,
        applyDiscountId: widget.applyDiscountId,
        orderTypeString: widget.orderTypeString,
        cartType: widget.cartType,
        transactionId: widget.transactionId,
      ),
    );

    if (!mounted) return;

    setState(() {
      _isCreatingOrder = false;
    });

    result.fold(
      (failure) {
        // Show error message - DO NOT close dialog on error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.message ?? 'Failed to create order'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
        // Dialog stays open so user can retry
      },
      (order) {
        // Order created successfully - only close and navigate on success
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Order created successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        // Close dialog first
        Navigator.of(context).pop(orderType.toLowerCase());

        // Navigate to payment screen after dialog closes
        if (widget.rootContext != null && widget.rootContext!.mounted) {
          Future.delayed(const Duration(milliseconds: 300), () {
            if (widget.rootContext!.mounted) {
              // Determine if grocery or product based on cartType
              final isGrocery = widget.cartType.toLowerCase() == 'grocery';
              final isProduct = false; // Can be enhanced if needed
              
              // Format total amount
              final totalAmount = '₹ ${order.totalPrice.toStringAsFixed(2)}';
              
              // Navigate to payment selection screen
              widget.rootContext!.push(
                '${AppRoutes.ecommercePaymentSelection}?totalAmount=${Uri.encodeComponent(totalAmount)}&isGrocery=${isGrocery.toString()}&isProduct=${isProduct.toString()}&orderId=${order.orderNowId}',
              );
            }
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return const SizedBox.shrink();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(11.139.r),
          border: Border.all(color: Colors.white, width: 0.928.w),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 22.28.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 0.46.w),
              child: Column(
                children: [
                  Text(
                    l10n.orderNowDialogTitle,
                    style: AppTypography.h3.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF303030),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    l10n.orderNowDialogSubtitle,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF737373),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            SizedBox(height: 15.h),
            _OrderOption(
              iconPath: 'assets/images/food/delivery_man.png',
              title: l10n.orderNowDialogPickup,
              description: l10n.orderNowDialogPickupDescription,
              isLoading: _isCreatingOrder,
              onTap: _isCreatingOrder
                  ? null
                  : () async {
                      widget.onPickupSelected?.call();

                      // Create order via API (API expects "Picup" not "Pickup")
                      // Dialog will close automatically on success inside _createOrder
                      await _createOrder('Picup');

                      // Only show pickup confirmation if order was successful
                      // The dialog closing indicates success
                      if (!mounted) return;
                    },
            ),
            SizedBox(height: 17.h),
            _OrderOption(
              iconPath: 'assets/images/food/delivery_bike.png',
              title: l10n.orderNowDialogDelivery,
              description: l10n.orderNowDialogDeliveryDescription,
              isLoading: _isCreatingOrder,
              onTap: _isCreatingOrder
                  ? null
                  : () async {
                      widget.onDeliverySelected?.call();

                      // Create order via API
                      // Dialog will close automatically on success inside _createOrder
                      await _createOrder('Delivery');

                      if (!mounted) return;
                    },
            ),
            SizedBox(height: 22.h),
          ],
        ),
      ),
    );
  }
}

class _OrderOption extends StatelessWidget {
  const _OrderOption({
    required this.iconPath,
    required this.title,
    required this.description,
    required this.onTap,
    this.isLoading = false,
  });

  final String iconPath;
  final String title;
  final String description;
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.5 : 1.0,
        child: Container(
          width: 306.317.w,
          height: 61.263.h,
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.18),
            borderRadius: BorderRadius.circular(5.569.r),
            border: Border.all(color: const Color(0xFF929292), width: 0.928.w),
          ),
          child: Row(
            children: [
              if (isLoading)
                SizedBox(
                  width: 38.986.w,
                  height: 38.986.w,
                  child: const ThemedLoader(strokeWidth: 2),
                )
              else
                Image.asset(
                  iconPath,
                  width: 38.986.w,
                  height: 38.986.w,
                  fit: BoxFit.cover,
                ),
              SizedBox(width: 6.498.w),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF303030),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      description,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        fontStyle: FontStyle.italic,
                        color: const Color(0xFF919191),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
