import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Detailed order progress view mirrored from design.
class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({super.key});

  static const _primaryItemImage =
      'assets/images/featured/product_sony_dslr.png';
  static const _secondaryItemImage =
      'assets/images/featured/product_iphone15.png';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final orderedOnLabel =
        (l10n?.translate('orderDetailsOrderedOn') ?? 'Ordered On: {date}')
            .replaceAll('{date}', '22 July 2025');
    final itemsLabel =
        (l10n?.translate('orderDetailsItems') ?? 'Items: {count} Items')
            .replaceAll('{count}', '2');
    final totalLabel =
        (l10n?.translate('orderDetailsTotal') ?? 'Total Amount: {amount}')
            .replaceAll('{amount}', '₹ 78,998');
    final deliveryAddressLabel =
        l10n?.translate('orderDetailsDeliveryAddress') ?? 'Delivery Address:';
    final continueLabel =
        l10n?.translate('orderDetailsContinueShopping') ?? 'Continue Shopping';
    final inProgressLabel =
        l10n?.translate('orderDetailsStatusInProgress') ?? 'In Progress..';
    final orderedOnDisplay = '🗓️ $orderedOnLabel';
    final itemsDisplay = '📦 $itemsLabel';
    final totalDisplay = '💰 $totalLabel';

    final steps = [
      _OrderDetailStep(
        title: l10n?.translate('orderDetailsStatusPlaced') ?? 'Order Placed',
        subtitle: '— 22 Jul, 3:45 PM',
        state: _OrderDetailState.completed,
      ),
      _OrderDetailStep(
        title:
            l10n?.translate('orderDetailsStatusConfirmed') ?? 'Order Confirmed',
        subtitle: '— 22 Jul, 3:48 PM',
        state: _OrderDetailState.completed,
      ),
      _OrderDetailStep(
        title:
            l10n?.translate('orderDetailsStatusPacked') ??
            'Order Need to be Packed',
        subtitle: '— $inProgressLabel',
        state: _OrderDetailState.current,
      ),
      _OrderDetailStep(
        title: l10n?.translate('orderDetailsStatusShipped') ?? 'Order Shipped',
        subtitle: null,
        state: _OrderDetailState.upcoming,
      ),
      _OrderDetailStep(
        title:
            l10n?.translate('orderDetailsStatusOutForDelivery') ??
            'Out for Delivery',
        subtitle: null,
        state: _OrderDetailState.upcoming,
      ),
      _OrderDetailStep(
        title: l10n?.translate('orderDetailsStatusDelivered') ?? 'Delivered',
        subtitle: null,
        state: _OrderDetailState.upcoming,
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 8.h),
                    Center(
                      child: Text(
                        orderedOnDisplay,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.lightBlack,
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                itemsDisplay,
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.lightBlack,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                totalDisplay,
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.lightBlack,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 16.w),
                        _OrderProductPreview(imagePath: _primaryItemImage),
                        SizedBox(width: 12.w),
                        _OrderProductPreview(imagePath: _secondaryItemImage),
                      ],
                    ),
                    SizedBox(height: 24.h),
                    const Divider(height: 0),
                    SizedBox(height: 24.h),
                    _OrderTimeline(steps: steps),
                    SizedBox(height: 24.h),
                    const Divider(height: 0),
                    SizedBox(height: 24.h),
                    Text(
                      deliveryAddressLabel,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'Anup N,\n#124, MG Road, Mangalore – 575001\n📞 +91 9876543210',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        height: 1.5,
                        color: const Color(0xFF575757),
                      ),
                    ),
                    SizedBox(height: 120.h),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 24.h),
              child: SizedBox(
                width: 1.sw,
                height: 52.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandRed,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  onPressed: () => context.go(AppRoutes.dashboard),
                  child: Text(
                    continueLabel,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 15.sp,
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
}

class _OrderTimeline extends StatelessWidget {
  const _OrderTimeline({required this.steps});

  final List<_OrderDetailStep> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          _OrderTimelineRow(
            step: steps[i],
            nextState: i < steps.length - 1 ? steps[i + 1].state : null,
            isLast: i == steps.length - 1,
          ),
      ],
    );
  }
}

class _OrderTimelineRow extends StatelessWidget {
  const _OrderTimelineRow({
    required this.step,
    required this.nextState,
    required this.isLast,
  });

  final _OrderDetailStep step;
  final _OrderDetailState? nextState;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final textColor = step.state.isActive
        ? AppColors.promotionGreen
        : const Color(0xFFBEBEBE);
    final subtitleColor = step.state == _OrderDetailState.upcoming
        ? const Color(0xFFCBCBCB)
        : const Color(0xFF909090);
    final connectorColor = step.state.isActive && (nextState?.isActive ?? false)
        ? AppColors.promotionGreen
        : const Color(0xFFDCDCDC);

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 24.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              _TimelineIndicator(state: step.state),
              if (!isLast)
                Container(width: 2.w, height: 36.h, color: connectorColor),
            ],
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                if (step.subtitle != null) ...[
                  SizedBox(height: 4.h),
                  Text(
                    step.subtitle!,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 13.sp,
                      color: subtitleColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineIndicator extends StatelessWidget {
  const _TimelineIndicator({required this.state});

  final _OrderDetailState state;

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case _OrderDetailState.completed:
        return Icon(
          Icons.check_circle,
          size: 24.w,
          color: AppColors.promotionGreen,
        );
      case _OrderDetailState.current:
        return Icon(
          Icons.autorenew,
          size: 24.w,
          color: AppColors.promotionGreen,
        );
      case _OrderDetailState.upcoming:
        return Icon(
          Icons.radio_button_unchecked,
          size: 24.w,
          color: const Color(0xFFDCDCDC),
        );
    }
  }
}

class _OrderDetailStep {
  const _OrderDetailStep({
    required this.title,
    required this.state,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final _OrderDetailState state;
}

enum _OrderDetailState { completed, current, upcoming }

extension on _OrderDetailState {
  bool get isActive =>
      this == _OrderDetailState.completed || this == _OrderDetailState.current;
}

class _OrderProductPreview extends StatelessWidget {
  const _OrderProductPreview({required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: Image.asset(
        imagePath,
        width: 72.w,
        height: 72.w,
        fit: BoxFit.cover,
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44.w,
      height: 44.w,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 2,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Icon(icon, size: 22.w, color: AppColors.lightBlack),
        ),
      ),
    );
  }
}
