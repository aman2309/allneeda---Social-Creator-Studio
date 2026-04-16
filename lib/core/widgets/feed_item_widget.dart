import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../themes/app_colors.dart';
import '../themes/app_typography.dart';

/// Feed item widget for social media posts
class FeedItemWidget extends StatelessWidget {
  const FeedItemWidget({
    super.key,
    required this.username,
    required this.userAvatar,
    required this.caption,
    required this.imageUrl,
    this.productTag,
    this.songName,
    this.isFollowing = false,
    this.onFollowTap,
    this.onLikeTap,
    this.onCommentTap,
    this.onShareTap,
    this.onCartTap,
  });

  final String username;
  final String userAvatar;
  final String caption;
  final String imageUrl;
  final String? productTag;
  final String? songName;
  final bool isFollowing;
  final VoidCallback? onFollowTap;
  final VoidCallback? onLikeTap;
  final VoidCallback? onCommentTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onCartTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1.sw,
      height: 564.h,
      color: Colors.black,
      child: Stack(
        children: [
          // Main image/video
          Positioned.fill(
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[300],
                  child: Icon(
                    Icons.image_outlined,
                    size: 100.w,
                    color: Colors.grey[600],
                  ),
                );
              },
            ),
          ),

          // Gradient overlay for better text visibility
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 200.h,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.7),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // User info (top)
          Positioned(
            left: 23.w,
            top: 15.h,
            child: _buildUserInfo(),
          ),

          // Right side actions
          Positioned(
            right: 12.w,
            bottom: 96.h,
            child: _buildActionButtons(),
          ),

          // Bottom caption and product info
          Positioned(
            left: 20.w,
            right: 70.w,
            bottom: 20.h,
            child: _buildBottomInfo(),
          ),

          // Progress bar at bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildProgressBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfo() {
    return Container(
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(25.r),
      ),
      child: Row(
        children: [
          // User avatar
          CircleAvatar(
            radius: 18.r,
            backgroundImage: NetworkImage(userAvatar),
            backgroundColor: Colors.grey[300],
            onBackgroundImageError: (exception, stackTrace) {},
            child: userAvatar.isEmpty
                ? Icon(Icons.person, size: 18.w, color: Colors.grey[600])
                : null,
          ),
          SizedBox(width: 8.w),
          // Username
          Text(
            username,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
          SizedBox(width: 12.w),
          // Follow button
          GestureDetector(
            onTap: onFollowTap,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: isFollowing ? Colors.grey[300] : AppColors.brandRed,
                borderRadius: BorderRadius.circular(18.r),
              ),
              child: Text(
                isFollowing ? 'Following' : 'Follow',
                style: AppTypography.button.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: isFollowing ? Colors.black : Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        _ActionButton(
          icon: Icons.favorite_border,
          onTap: onLikeTap,
        ),
        SizedBox(height: 20.h),
        _ActionButton(
          icon: Icons.chat_bubble_outline,
          onTap: onCommentTap,
        ),
        SizedBox(height: 20.h),
        _ActionButton(
          icon: Icons.bookmark_border,
          onTap: () {},
        ),
        SizedBox(height: 20.h),
        _ActionButton(
          icon: Icons.share_outlined,
          onTap: onShareTap,
        ),
        SizedBox(height: 20.h),
        _ActionButton(
          icon: Icons.more_vert,
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildBottomInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Product tag with cart icon
        if (productTag != null) ...[
          Row(
            children: [
              Icon(
                Icons.shopping_cart_outlined,
                size: 18.w,
                color: Colors.white,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  productTag!,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
        ],

        // Caption
        Text(
          caption,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.normal,
            color: Colors.white,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),

        // Song name
        if (songName != null) ...[
          SizedBox(height: 8.h),
          Row(
            children: [
              Icon(
                Icons.music_note,
                size: 14.w,
                color: Colors.white,
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  songName!,
                  style: AppTypography.caption.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.normal,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildProgressBar() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              flex: 44,
              child: Container(
                height: 2.h,
                color: Colors.white,
              ),
            ),
            Expanded(
              flex: 56,
              child: Container(
                height: 2.h,
                color: Colors.white.withOpacity(0.3),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Icon(
          icon,
          size: 22.w,
          color: Colors.white,
        ),
      ),
    );
  }
}

