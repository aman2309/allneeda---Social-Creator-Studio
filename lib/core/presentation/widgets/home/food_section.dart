import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/food_card.dart';

/// Data model representing a single food item displayed within [FoodSection].
class FoodSectionItem {
  const FoodSectionItem({
    this.imageUrl,
    required this.dishName,
    required this.restaurantName,
    required this.deliveryTime,
    required this.distance,
    required this.rating,
    this.cuisine,
    this.discountText,
    this.onTap,
    this.onFavorite,
    this.isFavorite = false,
  });

  final String? imageUrl;
  final String dishName;
  final String restaurantName;
  final String deliveryTime;
  final String distance;
  final String rating;
  final String? cuisine;
  final String? discountText;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;
  final bool isFavorite;
}

/// Reusable horizontal food carousel section with title and [FoodCard] items.
class FoodSection extends StatelessWidget {
  const FoodSection({
    super.key,
    required this.title,
    required this.items,
    this.subtitle,
    this.actionText,
    this.onActionTap,
  });

  final String title;
  final List<FoodSectionItem> items;
  final String? subtitle;
  final String? actionText;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
      ),
      margin: EdgeInsets.only(left: 5.w, right: 5.w, bottom: 10.h, top: 10.h),
      padding: EdgeInsets.only(bottom: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 7.h),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AppTypography.h3.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    if (actionText != null && onActionTap != null)
                      GestureDetector(
                        onTap: onActionTap,
                        behavior: HitTestBehavior.opaque,
                        child: Text(
                          actionText!,
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12.sp,
                            color: const Color(0xFFBFBFBF),
                            decoration: TextDecoration.underline,
                            decorationColor: const Color(0xFFBFBFBF),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 8.h),
                if (subtitle != null) ...[
                  Text(
                    subtitle!,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 12.sp,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: 7.h),
          SizedBox(
            height: 230.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 10.52.w),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Padding(
                  padding: EdgeInsets.only(
                    right: 18.767.w,
                    left: index == 0 ? 5.686.w : 0,
                  ),
                  child: FoodCard(
                    imageUrl: item.imageUrl,
                    dishName: item.dishName,
                    restaurantName: item.restaurantName,
                    deliveryTime: item.deliveryTime,
                    distance: item.distance,
                    rating: item.rating,
                    cuisine: item.cuisine,
                    discountText: item.discountText,
                    onTap:
                        item.onTap ??
                        () {
                          context.push(
                            AppRoutes.productDetail,
                            extra: {
                              'name': item.dishName,
                              'price': '₹299',
                              'images': item.imageUrl != null
                                  ? [item.imageUrl!]
                                  : ['assets/images/featured/product_iphone15.png'],
                            },
                          );
                        },
                    onFavorite: item.onFavorite,
                    isFavorite: item.isFavorite,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
