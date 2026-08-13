import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_comments_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_more_options_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/emoji_picker_widget.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/heart_animation_widget.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_bottom_navigation_bar.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:share_plus/share_plus.dart';

class SocialPostPreviewPage extends StatefulWidget {
  const SocialPostPreviewPage({
    super.key,
    this.imagePath,
    this.caption,
    this.musicTitle,
    this.musicThumbnailPath,
    this.location,
    this.hasVoteEffect = false,
    this.arEffectImagePath,
  });

  final String? imagePath;
  final String? caption;
  final String? musicTitle;
  final String? musicThumbnailPath;
  final String? location;
  final bool hasVoteEffect;
  final String? arEffectImagePath;

  @override
  State<SocialPostPreviewPage> createState() => _SocialPostPreviewPageState();
}

class _SocialPostPreviewPageState extends State<SocialPostPreviewPage> {
  final int _currentIndex = 0; // Default to 'Home'
  bool _isDropdownOpen = false;
  String _selectedOption = 'Trending';
  bool _isGiftDropdownOpen = false;
  bool _isEmojiPickerOpen = false;
  bool _showHeartAnimation = false;
  bool _isSoundEnabled = true;

  Widget _buildBackgroundPlaceholder() {
    return Container(
      color: const Color(0xFF2A2A2A),
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 100.w,
          color: Colors.white.withValues(alpha: 0.3),
        ),
      ),
    );
  }

  Widget _buildBaseBackgroundImage(String? imagePath) {
    final path = imagePath ?? 'assets/images/bg_image.webp';
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _buildBackgroundPlaceholder(),
      );
    }
    return Image.file(
      File(path),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) =>
          _buildBackgroundPlaceholder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // Full-screen background image
            Positioned.fill(
              child: widget.arEffectImagePath != null
                  ? Image.asset(
                      'assets/images/social/ar_effect_post_background.webp',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildBaseBackgroundImage(widget.imagePath);
                      },
                    )
                  : _buildBaseBackgroundImage(widget.imagePath),
            ),

            // Black overlay layer
            Positioned.fill(
              child: Container(color: Colors.black.withValues(alpha: 0.3)),
            ),

            // Dark overlay gradient at top
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 50.h,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF111111),
                      const Color(0xFF111111).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),

            // Dark overlay gradient at bottom
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: widget.hasVoteEffect
                  ? 220.h
                  : 100.h, // Increase height when vote button is showing
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      const Color(0xFF111111),
                      const Color(0xFF111111).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),

            // Top Left: "Trending" button with dropdown
            Positioned(
              left: 21.w,
              top: 20.h,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _isDropdownOpen = !_isDropdownOpen;
                  });
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 0.w, vertical: 3.h),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _selectedOption,
                        style: AppTypography.bodyLarge.copyWith(
                          fontSize: 24.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 15.w),
                      Transform.rotate(
                        angle: _isDropdownOpen
                            ? 3.14159
                            : 0, // 180 degrees when open
                        child: SvgPicture.asset(
                          'assets/icons/social/dropdown_arrow.svg',
                          width: 24.w,
                          height: 24.w,
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Tap outside to close dropdowns
            if (_isDropdownOpen || _isGiftDropdownOpen || _isEmojiPickerOpen)
              Positioned.fill(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _isDropdownOpen = false;
                      _isGiftDropdownOpen = false;
                      _isEmojiPickerOpen = false;
                    });
                  },
                  behavior: HitTestBehavior.translucent,
                  child: Container(color: Colors.transparent),
                ),
              ),

            // Dropdown Menu
            if (_isDropdownOpen)
              Positioned(
                top: 0.h,
                left: 21.w,
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 3.h),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _DropdownMenuItem(
                          text: 'Following',
                          isSelected: _selectedOption == 'Following',
                          onTap: () {
                            setState(() {
                              _selectedOption = 'Following';
                              _isDropdownOpen = false;
                            });
                          },
                        ),
                        SizedBox(height: 15.h),
                        _DropdownMenuItem(
                          text: 'For you',
                          isSelected: _selectedOption == 'For you',
                          onTap: () {
                            setState(() {
                              _selectedOption = 'For you';
                              _isDropdownOpen = false;
                            });
                          },
                        ),
                        SizedBox(height: 15.h),
                        _DropdownMenuItem(
                          text: 'Discover',
                          isSelected: _selectedOption == 'Discover',
                          onTap: () {
                            setState(() {
                              _selectedOption = 'Discover';
                              _isDropdownOpen = false;
                            });
                          },
                        ),
                        SizedBox(height: 15.h),
                        _DropdownMenuItem(
                          text: 'Local/Globally',
                          isSelected: _selectedOption == 'Local/Globally',
                          onTap: () {
                            setState(() {
                              _selectedOption = 'Local/Globally';
                              _isDropdownOpen = false;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Top Right: Notification bell
            Positioned(
              top: 20.h,
              right: 17.w,
              child: GestureDetector(
                onTap: () {
                  // Handle notification
                },
                child: Container(
                  width: 41.w,
                  height: 41.w,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.23),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/icons/social/notification_bell.svg',
                      width: 28.w,
                      height: 28.w,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Bottom Left: User Info & Caption
            Positioned(
              bottom: (widget.hasVoteEffect || widget.arEffectImagePath != null)
                  ? 82.h
                  : 20.h, // Adjust when vote/AR button is showing (62.h button + 20.h spacing)
              left: 20.w,
              right: 80.w,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // User Profile
                  Row(
                    children: [
                      Container(
                        width: 39.w,
                        height: 39.w,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/profile/profile_abhishek_raj.webp',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.person,
                                size: 24.w,
                                color: Colors.black,
                              );
                            },
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        'Jenny Wilson',
                        style: AppTypography.bodyLarge.copyWith(
                          fontSize: 15.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      // Follow button
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 11.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2623),
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Text(
                          'Follow',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 13.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 13.h),
                  // Caption
                  Text(
                    widget.caption ??
                        'Hi everyone, in this video I will sing a song\n#Song #music #love #beauty',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 13.sp,
                      color: Colors.white,
                      height: 1.4,
                    ),
                  ),
                  if (widget.musicTitle != null || widget.location != null) ...[
                    SizedBox(height: 10.h),
                    // Music Info and Location
                    Row(
                      children: [
                        if (widget.musicTitle != null) ...[
                          SvgPicture.asset(
                            'assets/icons/social/music_note.svg',
                            width: 18.w,
                            height: 18.w,
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            widget.musicTitle!,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 11.sp,
                              color: Colors.white,
                            ),
                          ),
                          if (widget.location != null) SizedBox(width: 10.w),
                        ],
                        if (widget.location != null) ...[
                          SvgPicture.asset(
                            'assets/icons/social/location.svg',
                            width: 18.w,
                            height: 18.w,
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.location_on,
                                size: 18.w,
                                color: Colors.white,
                              );
                            },
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            widget.location!,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 11.sp,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // Gift Options Dropdown
            if (_isGiftDropdownOpen)
              Positioned(
                right: 82.w,
                top: 430.h,
                child: Material(
                  color: Colors.transparent,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Rose Gift Option
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _isGiftDropdownOpen = false;
                          });
                        },
                        child: Container(
                          width: 38.w,
                          height: 41.h,
                          padding: EdgeInsets.symmetric(horizontal: 0.w),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.23),
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          child: Center(
                            child: Text(
                              '🌹',
                              style: TextStyle(
                                fontSize: 24.sp,
                                color: Colors.white,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 5.h),
                      // Diamond Gift Option
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _isGiftDropdownOpen = false;
                          });
                        },
                        child: Container(
                          width: 38.w,
                          height: 41.h,
                          padding: EdgeInsets.symmetric(horizontal: 0.w),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.23),
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          child: Center(
                            child: Text(
                              '💎',
                              style: TextStyle(
                                fontSize: 24.sp,
                                color: Colors.white,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Right Side Action Buttons
            Positioned(
              right: 14.w,
              top: 340.h,
              bottom: (widget.hasVoteEffect || widget.arEffectImagePath != null)
                  ? 62.h
                  : null, // Add bottom constraint when vote/AR button is showing
              child: ClipRect(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _SideActionButton(
                          iconAsset:
                              'assets/icons/social/home_feed/ic_heart.webp',
                          label: '6.3k',
                          onTap: () {
                            setState(() {
                              _isEmojiPickerOpen = !_isEmojiPickerOpen;
                              _isDropdownOpen = false;
                              _isGiftDropdownOpen = false;
                            });
                          },
                        ),
                        SizedBox(height: 20.h),
                        _SideActionButton(
                          iconAsset:
                              'assets/icons/social/home_feed/ic_comment.webp',
                          label: '3k',
                          onTap: () {
                            showModalBottomSheet(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(36.r),
                                ),
                              ),
                              context: context,
                              backgroundColor: Colors.transparent,
                              isScrollControlled: true,
                              builder: (context) => SocialCommentsBottomSheet(),
                            );
                          },
                        ),
                        SizedBox(height: 20.h),
                        _SideActionButton(
                          iconAsset:
                              'assets/icons/social/home_feed/ic_remake.webp',
                          label: '200',
                          onTap: () {
                            setState(() {
                              _isGiftDropdownOpen = !_isGiftDropdownOpen;
                              _isDropdownOpen = false;
                            });
                          },
                        ),
                        SizedBox(height: 20.h),
                        _SideActionButton(
                          iconAsset:
                              'assets/icons/social/home_feed/ic_share.webp',
                          label: '1.2k',
                          onTap: () async {
                            try {
                              final shareText = widget.caption != null
                                  ? widget.caption!
                                  : 'Check out my post! #Social';
                              await Share.share(
                                shareText,
                                subject: 'Social Post',
                              );
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Failed to share: $e'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                        ),
                        SizedBox(height: 20.h),
                        _SideActionButton(
                          iconAsset:
                              'assets/icons/social/home_feed/ic_threedot.webp',
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              backgroundColor: Colors.transparent,
                              isScrollControlled: true,
                              builder: (context) =>
                                  const SocialMoreOptionsBottomSheet(),
                            );
                          },
                        ),
                        // AR Effect Image (shown when AR effect is available)
                        if (widget.arEffectImagePath != null) ...[
                          SizedBox(height: 20.h),
                          GestureDetector(
                            onTap: () {
                              // Handle AR effect tap
                            },
                            child: Container(
                              width: 44.w,
                              height: 44.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.3),
                                  width: 2.w,
                                ),
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  widget.arEffectImagePath!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: const Color(0xFF2A2A2A),
                                      child: Icon(
                                        Icons.image_outlined,
                                        size: 24.w,
                                        color: Colors.white.withValues(
                                          alpha: 0.5,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),

            // Emoji Picker Bottom Sheet
            if (_isEmojiPickerOpen)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: EmojiPickerWidget(
                  onEmojiSelected: (emoji) {
                    setState(() {
                      _isEmojiPickerOpen = false;
                      _showHeartAnimation = true;
                    });
                  },
                  onSoundToggle: () {
                    setState(() {
                      _isSoundEnabled = !_isSoundEnabled;
                    });
                  },
                  isSoundEnabled: _isSoundEnabled,
                ),
              ),

            // Heart Animation Overlay
            if (_showHeartAnimation)
              Positioned.fill(
                child: HeartAnimationWidget(
                  onComplete: () {
                    setState(() {
                      _showHeartAnimation = false;
                    });
                  },
                ),
              ),

            // AR Effect Overlay (shown when post has AR effect)
            if (widget.arEffectImagePath != null) ...[
              // AR Effect Overlay Image
              Positioned(
                left: -29.w,
                top: 328.h,
                child: Image.asset(
                  'assets/images/social/ar_effect_overlay.webp',
                  width: 419.w,
                  height: 154.h,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 419.w,
                      height: 154.h,
                      color: Colors.transparent,
                    );
                  },
                ),
              ),
              // AR Effect Vector Overlay
              Positioned(
                left: 40.5.w,
                top: 348.07.h,
                child: SvgPicture.asset(
                  'assets/images/social/ar_effect_vector_overlay.svg',
                  width: 296.w,
                  height: 119.481.h,
                  fit: BoxFit.contain,
                  placeholderBuilder: (context) {
                    return Container(
                      width: 296.w,
                      height: 119.481.h,
                      color: Colors.transparent,
                    );
                  },
                ),
              ),
            ],

            // Add Vote/AR Button (shown when post has vote effect or AR effect)
            if (widget.hasVoteEffect || widget.arEffectImagePath != null)
              Positioned(
                bottom: 0.h, // Position at the very bottom
                left: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () {
                    if (widget.hasVoteEffect) {
                      // Handle add vote action
                    } else if (widget.arEffectImagePath != null) {
                      // Handle add AR action
                    }
                  },
                  child: Container(
                    height: 62.h,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Color(0xFF0E7C84), Color(0xFF6520AA)],
                      ),
                    ),
                    child: Center(
                      child: Text(
                        widget.hasVoteEffect ? 'Add Vote' : 'Add AR',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 15.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SocialBottomNavigationBar(
        currentIndex: _currentIndex,
        onItemTap: (index) {
          if (index != _currentIndex) {
            context.go('${AppRoutes.socialNavigation}?index=$index');
          }
        },
        localizations: localizations,
      ),
    );
  }
}

class _DropdownMenuItem extends StatelessWidget {
  const _DropdownMenuItem({
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 18.sp,
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SideActionButton extends StatelessWidget {
  const _SideActionButton({
    required this.iconAsset,
    this.label,
    required this.onTap,
  });

  final String iconAsset;
  final String? label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58.w,
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Center(
              child: iconAsset.toLowerCase().endsWith('.svg')
                  ? SvgPicture.asset(
                      iconAsset,
                      width: 32.w,
                      height: 32.w,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    )
                  : Image.asset(
                      iconAsset,
                      width: 32.w,
                      height: 32.w,
                      fit: BoxFit.contain,
                      color: Colors.white,
                      colorBlendMode: BlendMode.srcIn,
                    ),
            ),
          ),
          SizedBox(height: 3.h),
          if (label != null) ...[
            Text(
              label!,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12.sp,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
