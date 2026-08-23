import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/models/promotion.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';

/// Promotions page displaying curated offers.
class PromotionPage extends StatelessWidget {
  const PromotionPage({super.key});

  static const List<Promotion> _promotions = [
    Promotion(
      id: 'promo-1',
      title: 'Get 20% off your next order',
      subtitle: '• Get 20% off your next order',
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
      imageAsset:
          'assets/images/stripe_payment_social/food_chicken_over_rice.png',
      description:
          'Enjoy a 20% discount on your next stripe_payment_social delivery order. This offer is valid for orders over \$25 and can be used once per customer.',
      termsAndConditions:
          'This promotion is valid for a single use per customer. The discount applies only to stripe_payment_social orders and excludes delivery fees and taxes. Offer cannot be combined with other promotions. Valid until July 31, 2024.',
    ),
    Promotion(
      id: 'promo-2',
      title: 'Get 50% off on your first stripe_payment_social order',
      subtitle: 'Get 50% off on your first stripe_payment_social order',
      address: '607 Chesapeake Street Southeast, Washington, 6.8 mi',
      rating: 4.2,
      ratingCount: 4,
      originalPrice: r'$18',
      salePrice: r'$9',
      fromPrice: r'$7',
      promoPrice: r'$6.50',
      endsText: 'Ends Tomorrow',
      offerDetails: '50% off - \$18 Worth of Food/Drinks',
      badgeLabel: 'Limited Deal',
      imageAsset: 'assets/images/stripe_payment_social/food_chicken_burger.png',
      description:
          'Welcome to the tastiest savings! Receive 50% off your first stripe_payment_social delivery order when you spend at least \$18. Perfect for trying something new.',
      termsAndConditions:
          'Offer valid on first orders only. Discount excludes delivery fees, tips, and taxes. Not valid with other promotions. Offer ends July 31, 2024.',
    ),
    Promotion(
      id: 'promo-3',
      title: 'Fresh seafood platter special',
      subtitle: 'Fresh seafood platter special',
      address: '607 Chesapeake Street Southeast, Washington, 6.8 mi',
      rating: 4.5,
      ratingCount: 12,
      originalPrice: r'$25',
      salePrice: r'$14',
      fromPrice: r'$12',
      promoPrice: r'$10.50',
      endsText: 'Ends Tomorrow',
      offerDetails: '60% off - \$25 Worth of Food/Drinks',
      badgeLabel: 'Chef\'s Pick',
      imageAsset: 'assets/images/stripe_payment_social/food_fish_over_rice.png',
      description:
          'Savor our chef\'s seafood platter and enjoy generous savings on premium ingredients. Ideal for a weekend treat or special gathering.',
      termsAndConditions:
          'Valid for dine-in or delivery. Taxes and delivery fees excluded from discount. Cannot be combined with other offers. Promotion ends July 31, 2024.',
    ),
  ];

  void _onPromotionTap(BuildContext context, Promotion promotion) {
    context.push(AppRoutes.promotionDetail, extra: promotion);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            SizedBox(height: 24.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  'Promotions',
                  style: AppTypography.h2.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightBlack,
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: const _SearchAndLocationBar(),
            ),
            SizedBox(height: 16.h),
            Flexible(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: ListView.builder(
                  padding: EdgeInsets.only(bottom: 24.h),
                  itemCount: _promotions.length,
                  itemBuilder: (context, index) {
                    final promotion = _promotions[index];
                    return Column(
                      children: [
                        _PromotionCard(
                          promotion: promotion,
                          onTap: () => _onPromotionTap(context, promotion),
                        ),
                        if (index < _promotions.length - 1)
                          SizedBox(height: 16.h),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchAndLocationBar extends StatelessWidget {
  const _SearchAndLocationBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      height: 40.h,
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(40.r),
      ),
      child: Row(
        children: [
          Icon(Icons.search, size: 16.w, color: AppColors.lightBlack),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'Search',
              style: AppTypography.bodySmall.copyWith(
                fontSize: 14.sp,
                color: AppColors.lightBlack,
              ),
            ),
          ),
          Container(width: 1.w, height: 22.h, color: const Color(0xFFDDDDDD)),
          SizedBox(width: 12.w),
          Icon(Icons.location_on, size: 16.w, color: AppColors.lightBlack),
          SizedBox(width: 8.w),
          Text(
            'Falls Church',
            style: AppTypography.bodySmall.copyWith(
              fontSize: 14.sp,
              color: AppColors.lightBlack,
            ),
          ),
        ],
      ),
    );
  }
}

class _PromotionCard extends StatelessWidget {
  const _PromotionCard({required this.promotion, required this.onTap});

  final Promotion promotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFF888888)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PromotionImage(
                imageAsset: promotion.imageAsset,
                badgeLabel: promotion.badgeLabel,
              ),
              SizedBox(height: 16.h),
              Text(
                promotion.subtitle,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.lightBlack,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                promotion.address,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.lightBlack,
                ),
              ),
              SizedBox(height: 12.h),
              _RatingRow(
                rating: promotion.rating,
                ratingCount: promotion.ratingCount,
              ),
              SizedBox(height: 12.h),
              _PriceDetails(promotion: promotion),
              SizedBox(height: 12.h),
              Text(
                promotion.offerDetails,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.lightBlack,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromotionImage extends StatelessWidget {
  const _PromotionImage({required this.imageAsset, required this.badgeLabel});

  final String imageAsset;
  final String badgeLabel;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: Stack(
        children: [
          Image.asset(
            imageAsset,
            height: 164.h,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Positioned(
            top: 8.h,
            left: 8.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: const Color(0xFFF352D3),
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star, size: 12.w, color: Colors.white),
                  SizedBox(width: 6.w),
                  Text(
                    badgeLabel,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w500,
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

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.rating, required this.ratingCount});

  final double rating;
  final int ratingCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          rating.toStringAsFixed(1),
          style: AppTypography.bodySmall.copyWith(
            fontSize: 12.sp,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(width: 8.w),
        Row(
          children: List.generate(5, (index) {
            final icon = index < rating.floor()
                ? Icons.star
                : (index == rating.floor() && rating % 1 >= 0.5
                      ? Icons.star_half
                      : Icons.star_outline);
            return Padding(
              padding: EdgeInsets.only(right: index == 4 ? 0 : 4.w),
              child: Icon(icon, size: 12.w, color: const Color(0xFFFFBF00)),
            );
          }),
        ),
        SizedBox(width: 8.w),
        Text(
          '$ratingCount Ratings',
          style: AppTypography.bodySmall.copyWith(
            fontSize: 12.sp,
            color: AppColors.lightBlack,
          ),
        ),
      ],
    );
  }
}

class _PriceDetails extends StatelessWidget {
  const _PriceDetails({required this.promotion});

  final Promotion promotion;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: promotion.originalPrice,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  color: const Color(0xFF888888),
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              TextSpan(
                text: ' ',
                style: AppTypography.bodyMedium.copyWith(fontSize: 16.sp),
              ),
              TextSpan(
                text: promotion.salePrice,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  color: AppColors.promotionGreen,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              TextSpan(
                text: ' From ',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  color: AppColors.brandRed,
                ),
              ),
              TextSpan(
                text: promotion.fromPrice,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandRed,
                ),
              ),
              TextSpan(
                text: ' ${promotion.endsText}',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  color: AppColors.brandRed,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 6.h),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: promotion.promoPrice,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  color: const Color(0xFF8C09BC),
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(
                text: ' with promo ',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 13.sp,
                  color: const Color(0xFF8C09BC),
                ),
              ),
              TextSpan(
                text: promotion.endsText,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 13.sp,
                  color: const Color(0xFF8C09BC),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
