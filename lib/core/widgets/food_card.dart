import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../themes/app_colors.dart';
import '../themes/app_typography.dart';

/// Reusable food card widget for displaying food items
/// with image, details, rating, and discount badge
class FoodCard extends StatelessWidget {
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

  const FoodCard({
    super.key,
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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 245.w,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(9.845.r),
          border: Border.all(color: const Color(0xFFC6C6C6), width: 0.816.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.13),
              blurRadius: 12.r,
              offset: Offset(0, 0),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with favorite button and discount badge
            Stack(
              children: [
                // Food Image
                Container(
                  height: 113.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(9.845.r),
                    ),
                  ),
                  child: imageUrl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(7.397.r),
                          ),
                          child: Image.asset(
                            imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Center(
                                child: Icon(
                                  Icons.restaurant,
                                  size: 40.w,
                                  color: Colors.grey[400],
                                ),
                              );
                            },
                          ),
                        )
                      : Center(
                          child: Icon(
                            Icons.restaurant,
                            size: 40.w,
                            color: Colors.grey[400],
                          ),
                        ),
                ),

                // Favorite button (top-left)
                Positioned(
                  top: 11.31.h,
                  left: 11.31.w,
                  child: GestureDetector(
                    onTap: onFavorite,
                    child: Container(
                      width: 30.w,
                      height: 30.w,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20.r,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          size: 16.w,
                          color: isFavorite ? AppColors.brandRed : Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Content section
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: EdgeInsets.all(10.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Dish name
                        Text(
                          dishName,
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 11.423.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF303030),
                            height: 1.31,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 3.359.h),

                        // Restaurant name
                        Text(
                          restaurantName,
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 11.423.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF303030),
                            height: 1.31,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 3.359.h),

                        // Delivery time
                        Text(
                          '🕒 $deliveryTime',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 8.976.sp,
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                            height: 1.5,
                          ),
                        ),
                        SizedBox(height: 3.359.h),

                        // Distance and rating row
                        Row(
                          children: [
                            Text(
                              '📍 $distance',
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 8.976.sp,
                                fontWeight: FontWeight.w400,
                                color: Colors.black,
                                height: 1.5,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Container(
                              width: 2.466.w,
                              height: 2.466.w,
                              decoration: const BoxDecoration(
                                color: Colors.black,
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Icon(Icons.star, size: 8.22.w, color: Colors.amber),
                            SizedBox(width: 3.699.w),
                            Text(
                              rating,
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 8.976.sp,
                                fontWeight: FontWeight.w400,
                                color: Colors.black,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),

                        // Cuisine (optional)
                        if (cuisine != null) ...[
                          SizedBox(height: 3.359.h),
                          Text(
                            cuisine!,
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 8.976.sp,
                              fontWeight: FontWeight.w400,
                              color: Colors.black,
                              height: 1.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                // Discount badge (top-right)
                if (discountText != null) ...[
                  Expanded(
                    flex: 1,
                    child: Container(
                      height: 29.375.h,
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      margin: EdgeInsets.only(right: 10.w),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFFCF2027), // --sec
                            Color(0xFF691014),
                          ],
                        ),
                        border: Border.all(
                          color: const Color(0xFFCF2027),
                          width: 0.816.w,
                        ),
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(12.239.r),
                          bottomLeft: Radius.circular(12.239.r),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          discountText!,
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 11.423.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
