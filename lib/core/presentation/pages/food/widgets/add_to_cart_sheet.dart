import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/features/food/domain/entities/cart_item.dart';
import 'package:mr_amani_customer_app/features/food/domain/usecases/add_to_cart.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

Future<T?> showAddToCartSheet<T>({
  required BuildContext context,
  required int basePrice,
  String? itemId,
  String? serviceId,
  VoidCallback? onCheckout,
  List<AddToCartSizeOption> sizeOptions = defaultAddToCartSizeOptions,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: false,
    backgroundColor: Colors.transparent,
    builder: (_) => _AddToCartSheet(
      basePrice: basePrice,
      itemId: itemId,
      serviceId: serviceId,
      sizeOptions: sizeOptions,
      onCheckout: onCheckout,
    ),
  );
}

class _AddToCartSheet extends StatefulWidget {
  const _AddToCartSheet({
    required this.basePrice,
    this.itemId,
    this.serviceId,
    required this.sizeOptions,
    this.onCheckout,
  });

  final int basePrice;
  final String? itemId;
  final String? serviceId;
  final List<AddToCartSizeOption> sizeOptions;
  final VoidCallback? onCheckout;

  @override
  State<_AddToCartSheet> createState() => _AddToCartSheetState();
}

class _AddToCartSheetState extends State<_AddToCartSheet> {
  int _selectedSizeIndex = 0;
  int _quantity = 1;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sizeLabel = l10n?.searchSizeLabel ?? 'Size:';
    final quantityLabel = l10n?.searchQuantityLabel ?? 'Quantity:';
    final addToCartLabel = l10n?.cartAddToCart ?? 'Add to cart';

    final selectedOption = widget.sizeOptions[_selectedSizeIndex];
    final unitPrice = widget.basePrice + selectedOption.priceAdjustment;
    final total = unitPrice * _quantity;
    final quantityText = '$quantityLabel ₹ $unitPrice x $_quantity';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 18.r,
            offset: Offset(0, -4.h),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            sizeLabel,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
          SizedBox(height: 14.h),
          Row(
            children: List.generate(
              widget.sizeOptions.length,
              (index) => Padding(
                padding: EdgeInsets.only(right: 12.w),
                child: _SizeOptionChip(
                  option: widget.sizeOptions[index],
                  isSelected: index == _selectedSizeIndex,
                  onTap: () {
                    setState(() => _selectedSizeIndex = index);
                  },
                ),
              ),
            ),
          ),
          SizedBox(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightBlack,
                  ),
                  children: [
                    TextSpan(text: '$quantityText = '),
                    TextSpan(
                      text: '₹ $total',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandRed,
                      ),
                    ),
                  ],
                ),
              ),
              _QuantityControlPill(
                quantity: _quantity,
                onDecrement: () {
                  if (_quantity > 1) {
                    setState(() => _quantity -= 1);
                  }
                },
                onIncrement: () {
                  setState(() => _quantity += 1);
                },
              ),
            ],
          ),
          SizedBox(height: 24.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleAddToCart,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRed,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                disabledBackgroundColor: AppColors.brandRed.withOpacity(0.6),
              ),
              child: _isLoading
                  ? SizedBox(
                      height: 20.h,
                      width: 20.w,
                      child: ThemedLoader(useLightColor: true, strokeWidth: 2),
                    )
                  : Text(
                      addToCartLabel.toUpperCase(),
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleAddToCart() async {
    if (widget.itemId == null || widget.serviceId == null) {
      if (mounted) {
        Navigator.of(context).pop();
        widget.onCheckout?.call();
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      final selectedOption = widget.sizeOptions[_selectedSizeIndex];
      final unitPrice = widget.basePrice + selectedOption.priceAdjustment;
      final size = _selectedSizeIndex + 1;

      final result = await di.sl<AddToCart>()(
        products: [
          CartItem(
            itemId: widget.itemId!,
            size: size,
            quantity: _quantity,
            price: unitPrice.toDouble(),
            discountPrice: 0.0,
          ),
        ],
        serviceId: widget.serviceId!,
        status: true,
      );

      result.fold(
        (failure) {
          print('failure: $failure');
          if (mounted) Navigator.of(context).pop();
        },
        (cart) {
          print('cart: $cart');
          if (mounted) {
            Navigator.of(context).pop();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              AppSnackbar.showSuccess(
                'Item added to cart successfully',
                context: context,
              );
              if (widget.onCheckout != null) {
                widget.onCheckout!();
              } else {
                GoRouter.of(context).push(AppRoutes.yourCart);
              }
            });
          }
        },
      );
    } catch (e) {
      print('error: $e');
      if (mounted) {
        Navigator.of(context).pop();
        AppSnackbar.showError(
          'Failed to add item to cart. Please try again.',
          context: context,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

class AddToCartSizeOption {
  const AddToCartSizeOption({
    required this.label,
    required this.priceAdjustment,
  });

  final String label;
  final int priceAdjustment;
}

const List<AddToCartSizeOption> defaultAddToCartSizeOptions = [
  AddToCartSizeOption(label: '7"', priceAdjustment: 0),
  AddToCartSizeOption(label: '14"', priceAdjustment: 90),
  AddToCartSizeOption(label: '18"', priceAdjustment: 180),
];

class _SizeOptionChip extends StatelessWidget {
  const _SizeOptionChip({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final AddToCartSizeOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isSelected
        ? AppColors.brandRed
        : const Color(0xFFE5E5E5);
    final textColor = isSelected ? Colors.white : const Color(0xFFACACAC);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 68.w,
        height: 36.h,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.18),
                    blurRadius: 6.r,
                    offset: Offset(0, 4.h),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          option.label,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 14.sp,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

class _QuantityControlPill extends StatelessWidget {
  const _QuantityControlPill({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112.w,
      height: 40.h,
      decoration: BoxDecoration(
        color: AppColors.brandRed,
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandRed.withOpacity(0.25),
            blurRadius: 12.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _QuantityButton(icon: Icons.remove, onTap: onDecrement),
          Text(
            '$quantity',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          _QuantityButton(icon: Icons.add, onTap: onIncrement),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34.w,
        height: 34.w,
        margin: EdgeInsets.all(3.w),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18.w, color: AppColors.brandRed),
      ),
    );
  }
}

/// Shows a product add to cart sheet for shopping/product pages
/// This is used for products that have a price string and unit (e.g., "₹74,999" and "piece")
Future<T?> showProductAddToCartSheet<T>({
  required BuildContext context,
  required String price,
  String unit = 'piece',
  VoidCallback? onAddToCart,
  bool isProduct = false,
  String? shoppingItemId,
  String? serviceId,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: _ProductAddToCartSheet(
          price: price,
          unit: unit,
          onAddToCart: onAddToCart,
          isProduct: isProduct,
          shoppingItemId: shoppingItemId,
          serviceId: serviceId,
        ),
      );
    },
  );
}

class _ProductAddToCartSheet extends StatefulWidget {
  const _ProductAddToCartSheet({
    required this.price,
    required this.unit,
    this.onAddToCart,
    this.isProduct = false,
    this.shoppingItemId,
    this.serviceId,
  });

  final String price;
  final String unit;
  final VoidCallback? onAddToCart;
  final bool isProduct;
  final String? shoppingItemId;
  final String? serviceId;

  @override
  State<_ProductAddToCartSheet> createState() => _ProductAddToCartSheetState();
}

class _ProductAddToCartSheetState extends State<_ProductAddToCartSheet> {
  int _quantity = 1;
  bool _isLoading = false;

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

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 214.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 4.r,
            offset: Offset(0, -4.h),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(25.w, 32.h, 25.w, 16.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Choose Quantity',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.lightBlack,
                ),
              ),
              _buildBottomSheetQuantitySelector(),
            ],
          ),
          SizedBox(height: 25.h),
          RichText(
            text: TextSpan(
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.lightBlack,
              ),
              children: [
                const TextSpan(text: 'Total '),
                TextSpan(
                  text: '${widget.price} x $_quantity ${widget.unit}',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.promotionGreen,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 28.h),
          SizedBox(
            width: double.infinity,
            height: 55.h,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.promotionGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.zero,
                elevation: 0,
              ),
              onPressed: _isLoading ? null : _handleAddToCart,
              child: _isLoading
                  ? SizedBox(
                      height: 20.h,
                      width: 20.w,
                      child: ThemedLoader(useLightColor: true, strokeWidth: 2),
                    )
                  : Text(
                      'Add to Cart',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 16.sp,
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

  Widget _buildBottomSheetQuantitySelector() {
    return Container(
      width: 90.w,
      height: 30.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF14A66D), Color(0xFF095D34)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(38.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 9.1.r,
            offset: Offset(0, 9.1.h),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(width: 8.w),
          _buildSheetQuantityButton(
            icon: Icons.remove,
            onTap: _decrementQuantity,
          ),

          Spacer(),
          Text(
            '$_quantity',
            style: AppTypography.h3.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          Spacer(),
          _buildSheetQuantityButton(icon: Icons.add, onTap: _incrementQuantity),

          SizedBox(width: 8.w),
        ],
      ),
    );
  }

  Widget _buildSheetQuantityButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 19.1.w,
        height: 18.3.h,
        decoration: const BoxDecoration(
          color: Color(0xff34B065),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 12.w, color: Colors.white),
      ),
    );
  }

  Future<void> _handleAddToCart() async {
    // If shopping item ID and service ID are provided, use the cart API
    if (widget.shoppingItemId != null && widget.serviceId != null) {
      setState(() => _isLoading = true);

      try {
        // Parse price string to double (remove ₹ and commas)
        final priceString = widget.price
            .replaceAll('₹', '')
            .replaceAll(',', '')
            .trim();
        final itemPrice = double.tryParse(priceString) ?? 0.0;

        final result = await di.sl<AddToCart>()(
          products: [
            CartItem(
              itemId: widget.shoppingItemId!,
              size: 1, // Default size for shopping deals
              quantity: _quantity,
              price: itemPrice,
              discountPrice: 0.0,
            ),
          ],
          serviceId: widget.serviceId!,
          status: true,
          orderType: 'Normal',
          cartType: 'ShopingDeal',
        );

        result.fold(
          (failure) {
            if (mounted) {
              Navigator.of(context).pop();
              AppSnackbar.showError(
                failure.message ?? 'Failed to add item to cart',
                context: context,
              );
            }
          },
          (cart) {
            if (mounted) {
              Navigator.of(context).pop();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                AppSnackbar.showSuccess(
                  'Item added to cart successfully',
                  context: context,
                );
                final router = GoRouter.of(context);
                if (widget.onAddToCart != null) {
                  widget.onAddToCart!();
                } else {
                  router.push('${AppRoutes.yourCart}?isProduct=true');
                }
              });
            }
          },
        );
      } catch (e) {
        if (mounted) {
          Navigator.of(context).pop();
          AppSnackbar.showError(
            'Failed to add item to cart. Please try again.',
            context: context,
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    } else {
      // Original behavior for non-shopping items
      Navigator.of(context).pop();
      final router = GoRouter.of(context);
      if (widget.onAddToCart != null) {
        widget.onAddToCart!();
      } else {
        if (widget.isProduct) {
          router.push('${AppRoutes.yourCart}?isProduct=true');
        } else {
          router.push('${AppRoutes.yourCart}?isGrocery=true');
        }
      }
    }
  }
}
