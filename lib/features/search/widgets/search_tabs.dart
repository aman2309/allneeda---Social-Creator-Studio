import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/themes/app_colors.dart';

class SearchTabs extends StatelessWidget {
  final String activeType;
  final Function(String) onTypeChanged;

  const SearchTabs({
    super.key,
    required this.activeType,
    required this.onTypeChanged,
  });

  static const List<Map<String, dynamic>> categories = [
    {
      "key": "all",
      "label": "All",
      "asset": "assets/images/social/ic_mage_dots.png",
    },
    {
      "key": "users",
      "label": "Users",
      "asset": "assets/images/social/double_user.svg",
    },
    {
      "key": "sounds",
      "label": "Songs",
      "asset": "assets/images/social/ic_sound.png",
    },
    {
      "key": "videos",
      "label": "Videos",
      "asset": "assets/images/social/ic_video.png",
    },
    {
      "key": "live",
      "label": "Live",
      "asset": "assets/icons/social/live_video_icon.svg",
    },
    {
      "key": "hashtags",
      "label": "Hashtags",
      "asset": "assets/icons/social/hashtag_icon.svg",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: categories.map((item) {
          final isSelected = activeType == item["key"];

          return Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: GestureDetector(
              onTap: () => onTypeChanged(item["key"]),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.socialPrimaryAction
                      : const Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(100.r),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : Colors.white10,
                  ),
                ),
                child: Row(
                  children: [
                    _buildIcon(item, isSelected),
                    SizedBox(width: 8.w),
                    Text(
                      item["label"],
                      style: GoogleFonts.sora(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontSize: 13.sp,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildIcon(Map<String, dynamic> item, bool isSelected) {
    final color = isSelected ? Colors.white : Colors.white70;
    if (item.containsKey("asset")) {
      final asset = item["asset"] as String;
      if (asset.endsWith(".svg")) {
        return SvgPicture.asset(
          asset,
          width: 16.w,
          height: 16.w,
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        );
      } else {
        return Image.asset(
          asset,
          width: 16.w,
          height: 16.w,
          color: color,
          colorBlendMode: BlendMode.srcIn,
        );
      }
    }
    return Icon(item["icon"] as IconData, size: 16.w, color: color);
  }
}
