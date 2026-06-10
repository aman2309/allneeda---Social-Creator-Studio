import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

enum PostVisibility { everyone, friends, onlyYou }

extension PostVisibilityX on PostVisibility {
  String get label {
    switch (this) {
      case PostVisibility.everyone:
        return 'Everyone';
      case PostVisibility.friends:
        return 'Friends';
      case PostVisibility.onlyYou:
        return 'Only you';
    }
  }

  String? get subtitle {
    switch (this) {
      case PostVisibility.friends:
        return 'Followers you follow back';
      default:
        return null;
    }
  }
}

class PostPrivacyBottomSheet extends StatefulWidget {
  const PostPrivacyBottomSheet({super.key, this.initial = PostVisibility.everyone});

  final PostVisibility initial;

  static Future<PostVisibility?> show(
    BuildContext context, {
    PostVisibility initial = PostVisibility.everyone,
  }) {
    return showModalBottomSheet<PostVisibility>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      builder: (_) => PostPrivacyBottomSheet(initial: initial),
    );
  }

  @override
  State<PostPrivacyBottomSheet> createState() => _PostPrivacyBottomSheetState();
}

class _PostPrivacyBottomSheetState extends State<PostPrivacyBottomSheet> {
  late PostVisibility _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + 16.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 12.h),
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 16.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  'Privacy settings',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Positioned(
                  right: 0,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 32.w,
                      height: 32.w,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close, color: Colors.white, size: 18.w),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF353536),
                borderRadius: BorderRadius.circular(16.r),
              ),
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Who can view this post',
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  ...PostVisibility.values.map((v) => _buildOption(v)),
                ],
              ),
            ),
          ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }

  Widget _buildOption(PostVisibility visibility) {
    final isSelected = _selected == visibility;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() => _selected = visibility);
        Navigator.pop(context, visibility);
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    visibility.label,
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                  if (visibility.subtitle != null) ...[
                    SizedBox(height: 2.h),
                    Text(
                      visibility.subtitle!,
                      style: GoogleFonts.poppins(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withOpacity(0.5),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              width: 22.w,
              height: 22.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFFF467E)
                      : Colors.white.withOpacity(0.3),
                  width: isSelected ? 6.w : 1.5.w,
                ),
                color: isSelected ? Colors.transparent : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
