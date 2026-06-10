import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/core/presentation/models/promotion.dart';

/// Detailed view of a promotion.
class PromotionDetailPage extends StatelessWidget {
  const PromotionDetailPage({super.key, this.promotion});

  final Promotion? promotion;

  static const Promotion _fallbackPromotion = Promotion(
    id: 'promo-fallback',
    title: 'Get 20% off your next order',
    subtitle: 'ðŸ• Get 20% off your next order',
    address: '607 Chesapeake Street Southeast, Washington, 6.8 mi',
    rating: 4.2,
    ratingCount: 4,
    originalPrice: r'$20',
    salePrice: r'$10',
    fromPrice: r'$9',
    promoPrice: r'$8.10',
    endsText: 'Ends Tomorrow',
    offerDetails: '55% off - \$20 Worth of Food/Drinks',
    badgeLabel: 'Popular Gift',
    imageAsset: 'assets/images/food/food_chicken_over_rice.png',
    description:
        'Enjoy a 20% discount on your next food delivery order. This offer is valid for orders over \$25 and can be used once per customer.',
    termsAndConditions:
        'This promotion is valid for a single use per customer. The discount applies only to food orders and excludes delivery fees and taxes. Offer cannot be combined with other promotions. Valid until July 31, 2024.',
  );

  @override
  Widget build(BuildContext context) {
    final data = promotion ?? _fallbackPromotion;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false, locationName: 'New York'),
            SizedBox(height: 16.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Image.asset(
                  data.imageAsset,
                  height: 164.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(height: 24.h),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.title,
                      style: AppTypography.h2.copyWith(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1C0D0D),
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      data.description,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 14.sp,
                        color: const Color(0xFF1C0D0D),
                        height: 1.7,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Text(
                      'Terms and Conditions',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1C0D0D),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      data.termsAndConditions,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 14.sp,
                        color: const Color(0xFF1C0D0D),
                        height: 1.7,
                      ),
                    ),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
              child: SizedBox(
                width: double.infinity,
                height: 48.h,
                child: ElevatedButton(
                  onPressed: () => _handleUsePromotion(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.promotionGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Use Promotion',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            BottomNavBar(
              currentIndex: 4,
              onTap: (index) {
                if (index == 4) return;
                context.go('${AppRoutes.mainNavigation}?index=$index');
              },
              enableSafeArea: true,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleUsePromotion(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.35),
      builder: (dialogContext) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(91.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 10.r,
                    offset: Offset(0, 4.h),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: BoxDecoration(
                      color: AppColors.promotionGreen.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.copy,
                      size: 18.w,
                      color: AppColors.promotionGreen,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    'Promotion Code Copied',
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.promotionGreen,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

