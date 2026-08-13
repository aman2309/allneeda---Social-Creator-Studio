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
  const PostPrivacyBottomSheet({
    super.key,
    this.initial = PostVisibility.everyone,
  });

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
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF090909),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28.r),
          topRight: Radius.circular(28.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// Header
            _buildHeader(),

            Divider(
              height: 1,
              thickness: .6,
              color: Colors.white.withValues(alpha: .08),
            ),

            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  22.w,
                  20.h,
                  22.w,
                  MediaQuery.of(context).padding.bottom + 20.h,
                ),
                child: _buildBody(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        SizedBox(height: 10.h),

        /// Drag Handle
        Container(
          width: 52.w,
          height: 5.h,
          decoration: BoxDecoration(
            color: const Color(0xFF303030),
            borderRadius: BorderRadius.circular(100.r),
          ),
        ),

        SizedBox(height: 22.h),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: 22.w),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  "Privacy settings",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              GestureDetector(
                onTap: () => Navigator.pop(context),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 34.w,
                  height: 34.w,
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 28.sp,
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 18.h),
      ],
    );
  }

  Widget _buildBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Select who can see your post",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 15.sp,
            fontWeight: FontWeight.w500,
          ),
        ),

        SizedBox(height: 26.h),

        _buildPrivacyOption(
          icon: Icons.public,
          visibility: PostVisibility.everyone,
        ),

        SizedBox(height: 24.h),

        _buildPrivacyOption(
          icon: Icons.group_outlined,
          visibility: PostVisibility.friends,
        ),

        SizedBox(height: 24.h),

        _buildPrivacyOption(
          icon: Icons.lock_outline_rounded,
          visibility: PostVisibility.onlyYou,
        ),
      ],
    );
  }

  Widget _buildPrivacyOption({
    required IconData icon,
    required PostVisibility visibility,
  }) {
    final bool isSelected = _selected == visibility;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() => _selected = visibility);

        Future.delayed(const Duration(milliseconds: 120), () {
          if (mounted) {
            Navigator.pop(context, visibility);
          }
        });
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// Left Icon
          SizedBox(
            width: 34.w,
            child: Icon(icon, color: Colors.white, size: 26.sp),
          ),

          SizedBox(width: 14.w),

          /// Title + Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  visibility.label,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                if (visibility.subtitle != null) ...[
                  SizedBox(height: 3.h),

                  Text(
                    visibility.subtitle!,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF8E8E93),
                      fontSize: 13.sp,
                      height: 1.25,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ],
            ),
          ),

          SizedBox(width: 12.w),

          _buildRadio(isSelected),
        ],
      ),
    );
  }

  Widget _buildRadio(bool selected) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 28.w,
      height: 28.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF6D6D6D), width: 1.5),
      ),
      child: selected
          ? Center(
              child: Container(
                width: 22.w,
                height: 22.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF56B9FF),
                      Color(0xFF8A5BFF),
                      Color(0xFFE63F8D),
                    ],
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
