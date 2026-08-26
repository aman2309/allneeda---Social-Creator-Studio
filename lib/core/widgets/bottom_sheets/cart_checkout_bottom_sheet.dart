import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class CartCheckoutBottomSheet extends StatefulWidget {
  const CartCheckoutBottomSheet({
    super.key,
    this.deliveryAddress = 'House No 12.3 Sector 16-A, Film City, Noida',
    this.totalAmount = '₹ 76,998',
    this.amountToBePaid = '₹ 78,998',
    this.onEditAddress,
    this.onApplyPromocode,
    this.onOrderNow,
  });

  final String deliveryAddress;
  final String totalAmount;
  final String amountToBePaid;
  final VoidCallback? onEditAddress;
  final VoidCallback? onApplyPromocode;
  final VoidCallback? onOrderNow;

  static Future<void> show(
    BuildContext context, {
    String? deliveryAddress,
    String? totalAmount,
    String? amountToBePaid,
    VoidCallback? onEditAddress,
    VoidCallback? onApplyPromocode,
    VoidCallback? onOrderNow,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) => CartCheckoutBottomSheet(
        deliveryAddress:
            deliveryAddress ?? 'House No 12.3 Sector 16-A, Film City, Noida',
        totalAmount: totalAmount ?? '₹ 76,998',
        amountToBePaid: amountToBePaid ?? '₹ 78,998',
        onEditAddress: onEditAddress,
        onApplyPromocode: onApplyPromocode,
        onOrderNow: onOrderNow,
      ),
    );
  }

  @override
  State<CartCheckoutBottomSheet> createState() =>
      _CartCheckoutBottomSheetState();
}

class _CartCheckoutBottomSheetState extends State<CartCheckoutBottomSheet> {
  final TextEditingController _promocodeController = TextEditingController();

  @override
  void dispose() {
    _promocodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      child: Container(
        color: Colors.black,
        padding: EdgeInsets.fromLTRB(22.w, 23.h, 22.w, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DeliveryAddressSection(
              address: widget.deliveryAddress,
              onEdit: widget.onEditAddress ?? () {},
            ),
            SizedBox(height: 13.h),
            _PromocodeSection(
              controller: _promocodeController,
              onApply: widget.onApplyPromocode ?? () {},
            ),
            SizedBox(height: 9.h),
            _TotalAmountSection(totalAmount: widget.totalAmount),
            SizedBox(height: 9.h),
            _AmountToBePaidSection(amount: widget.amountToBePaid),
            SizedBox(height: 9.h),
            _OrderNowButton(
              onTap: () {
                Navigator.of(context).pop();
                context.push(
                  '${AppRoutes.socialPaymentSelection}?totalAmount=${Uri.encodeComponent(widget.amountToBePaid)}',
                );
              },
            ),
            SizedBox(height: 34.h),
          ],
        ),
      ),
    );
  }
}

class _DeliveryAddressSection extends StatelessWidget {
  const _DeliveryAddressSection({required this.address, required this.onEdit});

  final String address;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'DELIVERY ADDRESS',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
            GestureDetector(
              onTap: onEdit,
              child: Text(
                'EDIT',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 3.h),
        Container(
          width: 350.w,
          height: 62.h,
          decoration: BoxDecoration(
            color: const Color(0xFF353536),
            borderRadius: BorderRadius.circular(8.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 10.h),
          child: Row(
            children: [
              Icon(Icons.home_rounded, color: Colors.white, size: 24.w),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  address,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PromocodeSection extends StatelessWidget {
  const _PromocodeSection({required this.controller, required this.onApply});

  final TextEditingController controller;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 350.w,
      height: 45.h,
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(23.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF8C8B8B),
              ),
              decoration: InputDecoration(
                hintText: 'Enter Promocode',
                hintStyle: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF8C8B8B),
                ),
                border: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          GestureDetector(
            onTap: onApply,
            child: Container(
              width: 79.w,
              height: 25.h,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
                ),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Center(
                child: Text(
                  'Apply',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalAmountSection extends StatelessWidget {
  const _TotalAmountSection({required this.totalAmount});

  final String totalAmount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'TOTAL: ',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        SizedBox(width: 9.w),
        Row(
          children: [
            Text(
              totalAmount,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 9.w),
            Text(
              '+ Tax %',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AmountToBePaidSection extends StatelessWidget {
  const _AmountToBePaidSection({required this.amount});

  final String amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'AMOUNT TO BE PAID - ',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
          ).createShader(bounds),
          child: Text(
            amount,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _OrderNowButton extends StatelessWidget {
  const _OrderNowButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 350.w,
        height: 54.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
          ),
          borderRadius: BorderRadius.circular(39.r),
        ),
        child: Center(
          child: Text(
            'ORDER NOW',
            style: AppTypography.h4.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
