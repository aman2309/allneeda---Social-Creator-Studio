import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/checkout_bottom_sheet.dart';

class ProductDetailBottomSheet extends StatelessWidget {
  const ProductDetailBottomSheet({
    super.key,
    this.productImage,
    this.price = '\$49.00',
    this.description =
        'Lorem Ipsum is simply dummy text of the printing industry.',
    this.productTitle = 'Premium Quality Ready To Wear Showroom Finished...',
    this.rating = '3.0',
    this.reviewCount = '3',
    this.soldCount = '40',
    this.onBuyNow,
  });

  final String? productImage;
  final String price;
  final String description;
  final String productTitle;
  final String rating;
  final String reviewCount;
  final String soldCount;
  final VoidCallback? onBuyNow;

  static Future<void> show(
    BuildContext context, {
    String? productImage,
    String? price,
    String? description,
    String? productTitle,
    String? rating,
    String? reviewCount,
    String? soldCount,
    VoidCallback? onBuyNow,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => ProductDetailBottomSheet(
        productImage: productImage,
        price: price ?? '\$49.00',
        description:
            description ??
            'Lorem Ipsum is simply dummy text of the printing industry.',
        productTitle:
            productTitle ??
            'Premium Quality Ready To Wear Showroom Finished...',
        rating: rating ?? '3.0',
        reviewCount: reviewCount ?? '3',
        soldCount: soldCount ?? '40',
        onBuyNow: onBuyNow,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      child: Container(
        color: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ProductImage(
              imagePath:
                  productImage ??
                  'assets/images/social/product_detail_image.webp',
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(26.w, 0, 26.w, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),
                  _PriceDisplay(price: price),
                  SizedBox(height: 8.h),
                  _DescriptionText(text: description),
                  SizedBox(height: 8.h),
                  _ProductTitle(text: productTitle),
                  SizedBox(height: 16.h),
                  _RatingAndSoldInfo(
                    rating: rating,
                    reviewCount: reviewCount,
                    soldCount: soldCount,
                  ),
                  SizedBox(height: 30.h),
                  _ActionButtons(
                    onAddToCart: () {
                      Navigator.of(context).pop();
                      context.push(AppRoutes.socialCart);
                    },
                    onBuyNow:
                        onBuyNow ??
                        () {
                          Navigator.of(context).pop();
                          CheckoutBottomSheet.show(
                            context,
                            productImages: const [
                              'assets/images/social/product_image_1.webp',
                              'assets/images/social/product_image_2.webp',
                              'assets/images/social/product_image_3.webp',
                            ],
                            price: price,
                            color: 'Yellow',
                            selectedSize: 'XS. 34',
                            description: description,
                          );
                        },
                  ),
                  SizedBox(height: 34.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 308.h,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        child: Image.asset(imagePath, fit: BoxFit.contain),
      ),
    );
  }
}

class _PriceDisplay extends StatelessWidget {
  const _PriceDisplay({required this.price});

  final String price;

  @override
  Widget build(BuildContext context) {
    final parts = price.split('.');
    final dollarSign = parts[0].substring(0, 1);
    final wholeNumber = parts[0].substring(1);
    final decimal = parts.length > 1 ? '.${parts[1]}' : '';

    return RichText(
      text: TextSpan(
        style: AppTypography.h3.copyWith(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
        children: [
          TextSpan(text: dollarSign),
          TextSpan(
            text: wholeNumber,
            style: AppTypography.h3.copyWith(
              fontSize: 32.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          if (decimal.isNotEmpty)
            TextSpan(
              text: decimal,
              style: AppTypography.h3.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
        ],
      ),
    );
  }
}

class _DescriptionText extends StatelessWidget {
  const _DescriptionText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.bodyMedium.copyWith(
        fontSize: 12.sp,
        fontWeight: FontWeight.w500,
        color: Colors.black,
        height: 1.4,
      ),
    );
  }
}

class _ProductTitle extends StatelessWidget {
  const _ProductTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.bodyMedium.copyWith(
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
        color: Colors.black,
        height: 1.4,
      ),
    );
  }
}

class _RatingAndSoldInfo extends StatelessWidget {
  const _RatingAndSoldInfo({
    required this.rating,
    required this.reviewCount,
    required this.soldCount,
  });

  final String rating;
  final String reviewCount;
  final String soldCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          rating,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black,
            height: 1.4,
          ),
        ),
        SizedBox(width: 8.w),
        SizedBox(
          width: 16.w,
          height: 15.h,
          child: SvgPicture.asset(
            'assets/icons/social/star_icon.svg',
            fit: BoxFit.contain,
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          '($reviewCount)',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w500,
            color: Colors.black,
            height: 1.4,
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          soldCount,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black,
            height: 1.4,
          ),
        ),
        SizedBox(width: 4.w),
        Text(
          'sold',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w500,
            color: Colors.black.withValues(alpha: 0.6),
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({required this.onAddToCart, required this.onBuyNow});

  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            label: 'Add to cart',
            backgroundColor: const Color(0xFFD9D9D9),
            textColor: Colors.black,
            onTap: onAddToCart,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: _ActionButton(
            label: 'Buy now',
            backgroundColor: AppColors.brandRed,
            textColor: Colors.white,
            onTap: onBuyNow,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    required this.onTap,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 55.h,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTypography.h3.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: textColor,
              height: 1.4,
            ),
          ),
        ),
      ),
    );
  }
}
