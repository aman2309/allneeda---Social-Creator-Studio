import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../features/food/domain/usecases/create_order.dart';
import '../../../features/food/presentation/providers/cart_provider.dart';
import '../../di/injection_container.dart' as di;
import '../../localization/app_localizations.dart';
import '../../navigation/app_routes.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_typography.dart';
import '../../widgets/loaders/themed_loader.dart';
import '../../utils/app_snackbar.dart';

/// Bottom sheet shown when user selects pickup option, confirming pickup details and order
class PickupConfirmationBottomSheet extends StatelessWidget {
  const PickupConfirmationBottomSheet({
    super.key,
    this.totalAmount = 630,
    this.taxAmount = 10,
    this.onConfirmOrder,
    this.isGrocery = false,
    this.isProduct = false,
  });

  final int totalAmount;
  final int taxAmount;
  final VoidCallback? onConfirmOrder;
  final bool isGrocery;
  final bool isProduct;

  static Future<void> show(
    BuildContext context, {
    int? totalAmount,
    int? taxAmount,
    VoidCallback? onConfirmOrder,
    bool isGrocery = false,
    bool isProduct = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) => PickupConfirmationBottomSheet(
        totalAmount: totalAmount ?? 630,
        taxAmount: taxAmount ?? 10,
        onConfirmOrder: onConfirmOrder,
        isGrocery: isGrocery,
        isProduct: isProduct,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return const SizedBox.shrink();

    final amountToBePaid = totalAmount + taxAmount;

    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      child: Container(
        color: Colors.white,
        padding: EdgeInsets.fromLTRB(21.w, 20.h, 21.w, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PickupAddressSection(
              title: l10n.pickupConfirmationTitle,
              pickupText: l10n.pickupConfirmationInShopPickup,
            ),
            SizedBox(height: 20.h),
            _InstructionsText(
              instructions: l10n.pickupConfirmationInstructions,
            ),
            SizedBox(height: 20.h),
            _TotalSection(
              total: totalAmount,
              tax: taxAmount,
              totalLabel: l10n.pickupConfirmationTotal,
              taxLabel: l10n.pickupConfirmationTax,
            ),
            SizedBox(height: 20.h),
            _AmountToBePaidSection(
              amount: amountToBePaid,
              label: l10n.pickupConfirmationAmountToBePaid,
            ),
            SizedBox(height: 21.h),
            _ConfirmOrderButton(
              label: l10n.pickupConfirmationConfirmOrder,
              isGrocery: isGrocery,
              isProduct: isProduct,
            ),
            SizedBox(height: 34.h),
          ],
        ),
      ),
    );
  }
}

class _PickupAddressSection extends StatelessWidget {
  const _PickupAddressSection({required this.title, required this.pickupText});

  final String title;
  final String pickupText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(height: 12.h),
        Container(
          height: 48.h,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(8.r),
          ),
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            pickupText,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF606268),
            ),
          ),
        ),
      ],
    );
  }
}

class _InstructionsText extends StatelessWidget {
  const _InstructionsText({required this.instructions});

  final String instructions;

  @override
  Widget build(BuildContext context) {
    return Text(
      instructions,
      style: AppTypography.bodyMedium.copyWith(
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF818181),
        height: 1.6,
      ),
    );
  }
}

class _TotalSection extends StatelessWidget {
  const _TotalSection({
    required this.total,
    required this.tax,
    required this.totalLabel,
    required this.taxLabel,
  });

  final int total;
  final int tax;
  final String totalLabel;
  final String taxLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          totalLabel.toUpperCase(),
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(width: 9.w),
        RichText(
          text: TextSpan(
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
            children: [
              TextSpan(text: '₹ $total + '),
              TextSpan(text: taxLabel),
            ],
          ),
        ),
      ],
    );
  }
}

class _AmountToBePaidSection extends StatelessWidget {
  const _AmountToBePaidSection({required this.amount, required this.label});

  final int amount;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTypography.h3.copyWith(
            fontSize: 17.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(width: 2.w),
        Text(
          '₹ $amount',
          style: AppTypography.h3.copyWith(
            fontSize: 17.sp,
            fontWeight: FontWeight.w800,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}

class _ConfirmOrderButton extends StatefulWidget {
  const _ConfirmOrderButton({
    required this.label,
    this.isGrocery = false,
    this.isProduct = false,
  });

  final String label;
  final bool isGrocery;
  final bool isProduct;

  @override
  State<_ConfirmOrderButton> createState() => _ConfirmOrderButtonState();
}

class _ConfirmOrderButtonState extends State<_ConfirmOrderButton> {
  bool _isLoading = false;

  Future<void> _handleConfirmOrder() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      // Get cart provider
      final cartProvider = Provider.of<CartProvider>(context, listen: false);

      // Determine cart type
      final cartType = widget.isProduct
          ? 'ShopingDeal'
          : (widget.isGrocery ? 'Grocery' : 'Restaurant');

      // Filter carts by cartType
      final filteredCarts = cartProvider.carts
          .where((cart) => cart.cartType == cartType)
          .toList();

      if (filteredCarts.isEmpty) {
        if (mounted) {
          AppSnackbar.showError(
            'No items in cart. Please add items to cart first.',
            context: context,
          );
        }
        return;
      }

      // Get all items from filtered carts
      final allItems = filteredCarts.expand((cart) => cart.products).toList();

      if (allItems.isEmpty) {
        if (mounted) {
          AppSnackbar.showError(
            'No items in cart. Please add items to cart first.',
            context: context,
          );
        }
        return;
      }

      // Call CreateOrder use case
      final createOrder = di.sl<CreateOrder>();
      final result = await createOrder(
        CreateOrderParams(
          paymentMethodId: 1, // Default payment method ID
          deliveryAddressId: 1, // Default delivery address ID
          orderType: 'Picup', // Pickup order
          products: allItems,
          orderTypeString: 'Normal',
          cartType: cartType,
        ),
      );

      result.fold(
        (failure) {
          if (mounted) {
            AppSnackbar.showError(
              failure.message ?? 'Failed to create order. Please try again.',
              context: context,
            );
          }
        },
        (order) {
          if (mounted) {
            Navigator.of(context).pop();
            AppSnackbar.showSuccess(
              'Order created successfully!',
              context: context,
            );
            // Navigate to payment selection or order confirmation
            final queryParams = <String, String>{
              'totalAmount': '₹ ${order.totalPrice.toStringAsFixed(2)}',
            };
            if (widget.isProduct) {
              queryParams['isProduct'] = 'true';
            } else if (widget.isGrocery) {
              queryParams['isGrocery'] = 'true';
            }
            final queryString = queryParams.entries
                .map((e) => '${e.key}=${e.value}')
                .join('&');
            GoRouter.of(
              context,
            ).push('${AppRoutes.ecommercePaymentSelection}?$queryString');
          }
        },
      );
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(
          'Failed to create order. Please try again.',
          context: context,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGreenButton = widget.isGrocery || widget.isProduct;
    return GestureDetector(
      onTap: _isLoading ? null : _handleConfirmOrder,
      child: Container(
        width: double.infinity,
        height: 57.h,
        decoration: BoxDecoration(
          color: _isLoading
              ? (isGreenButton
                    ? const Color(0xFF00B545).withOpacity(0.6)
                    : AppColors.brandRed.withOpacity(0.6))
              : (isGreenButton ? const Color(0xFF00B545) : AppColors.brandRed),
          borderRadius: BorderRadius.circular(39.r),
        ),
        alignment: Alignment.center,
        child: _isLoading
            ? SizedBox(
                width: 24.w,
                height: 24.h,
                child: ThemedLoader(
                  useLightColor: true,
                  size: 24.w,
                  strokeWidth: 2,
                ),
              )
            : Text(
                widget.label.toUpperCase(),
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}
