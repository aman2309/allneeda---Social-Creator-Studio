import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

/// Colors tuned for visibility on dark/black backgrounds (most app screens).
/// Base/highlight create the shimmer animation; child color defines visible shapes.
const _shimmerBaseColor = Color(0xFF6B6B6B);
const _shimmerHighlightColor = Color(0xFFB5B5B5);
const _shimmerChildColor = Color(0xFF5C5C5C);

/// Reusable shimmer loading widget for lists, grids, and single cards.
class ShimmerListLoader extends StatelessWidget {
  const ShimmerListLoader({
    super.key,
    this.itemCount = 6,
    this.itemHeight,
    this.padding,
    this.itemBuilder,
  });

  /// Fill color for the placeholder shapes drawn inside the shimmer
  /// animation. Exposed so callers building a custom [itemBuilder] don't
  /// need to redeclare this literal themselves.
  static const childColor = _shimmerChildColor;

  final int itemCount;
  final double? itemHeight;
  final EdgeInsetsGeometry? padding;
  final Widget Function(BuildContext, int)? itemBuilder;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: _shimmerBaseColor,
      highlightColor: _shimmerHighlightColor,
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding:
            padding ?? EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        itemCount: itemCount,
        itemBuilder:
            itemBuilder ??
            (context, index) {
              return Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: _ShimmerListItem(height: itemHeight ?? 60.h),
              );
            },
      ),
    );
  }
}

/// Shimmer loader for grid layouts (e.g. gifts, stickers).
class ShimmerGridLoader extends StatelessWidget {
  const ShimmerGridLoader({
    super.key,
    this.itemCount = 8,
    this.crossAxisCount = 4,
    this.childAspectRatio = 1.0,
    this.padding,
  });

  final int itemCount;
  final int crossAxisCount;
  final double childAspectRatio;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: _shimmerBaseColor,
      highlightColor: _shimmerHighlightColor,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: padding ?? EdgeInsets.all(16.w),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h,
          childAspectRatio: childAspectRatio,
        ),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              color: _shimmerChildColor,
              borderRadius: BorderRadius.circular(12.r),
            ),
          );
        },
      ),
    );
  }
}

/// Shimmer loader for a single card or placeholder.
class ShimmerCardLoader extends StatelessWidget {
  const ShimmerCardLoader({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
  });

  final double? width;
  final double? height;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: _shimmerBaseColor,
      highlightColor: _shimmerHighlightColor,
      child: Container(
        width: width ?? double.infinity,
        height: height ?? 80.h,
        decoration: BoxDecoration(
          color: _shimmerChildColor,
          borderRadius: BorderRadius.circular(borderRadius ?? 12.r),
        ),
      ),
    );
  }
}

/// Standard shimmer item for list rows (avatar + text lines).
class _ShimmerListItem extends StatelessWidget {
  const _ShimmerListItem({this.height});

  final double? height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height ?? 60.h,
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: _shimmerChildColor,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 140.w,
                  height: 12.h,
                  decoration: BoxDecoration(
                    color: _shimmerChildColor,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  width: 90.w,
                  height: 10.h,
                  decoration: BoxDecoration(
                    color: _shimmerChildColor,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shimmer item for comment list rows (avatar + text lines).
class ShimmerCommentItem extends StatelessWidget {
  const ShimmerCommentItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: SizedBox(
        height: 56.h,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: _shimmerChildColor,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 100.w,
                    height: 10.h,
                    decoration: BoxDecoration(
                      color: _shimmerChildColor,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    width: double.infinity,
                    height: 12.h,
                    decoration: BoxDecoration(
                      color: _shimmerChildColor,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Container(
                    width: 180.w,
                    height: 12.h,
                    decoration: BoxDecoration(
                      color: _shimmerChildColor,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer loader for comment lists.
class ShimmerCommentListLoader extends StatelessWidget {
  const ShimmerCommentListLoader({super.key, this.itemCount = 6, this.padding});

  final int itemCount;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: _shimmerBaseColor,
      highlightColor: _shimmerHighlightColor,
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: padding ?? EdgeInsets.fromLTRB(20.w, 34.h, 20.w, 20.h),
        itemCount: itemCount,
        itemBuilder: (context, index) => const ShimmerCommentItem(),
      ),
    );
  }
}

/// Standard shimmer loader for chat message histories.
///
/// Keeps the chat header and composer visible while only the message rows
/// animate, avoiding a page-wide blocking loader.
class ShimmerMessageListLoader extends StatelessWidget {
  const ShimmerMessageListLoader({super.key, this.itemCount = 7, this.padding});

  final int itemCount;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return ShimmerListLoader(
      itemCount: itemCount,
      padding: padding ?? EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 24.h),
      itemBuilder: (context, index) {
        final isOwn = index.isOdd;
        final bubbleWidth = index % 3 == 0 ? 210.w : 150.w;
        return Padding(
          padding: EdgeInsets.only(bottom: 14.h),
          child: Row(
            mainAxisAlignment: isOwn
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isOwn) ...[
                Container(
                  width: 38.w,
                  height: 38.w,
                  decoration: const BoxDecoration(
                    color: _shimmerChildColor,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 9.w),
              ],
              Column(
                crossAxisAlignment: isOwn
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Container(
                    width: bubbleWidth,
                    height: index % 3 == 0 ? 72.h : 46.h,
                    decoration: BoxDecoration(
                      color: _shimmerChildColor,
                      borderRadius: BorderRadius.circular(17.r),
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Container(
                    width: 52.w,
                    height: 8.h,
                    decoration: BoxDecoration(
                      color: _shimmerChildColor,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Shimmer item for song/music list rows (album art + text + duration).
class ShimmerSongItem extends StatelessWidget {
  const ShimmerSongItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: _shimmerChildColor,
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 160.w,
                  height: 12.h,
                  decoration: BoxDecoration(
                    color: _shimmerChildColor,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 6.h),
                Container(
                  width: 100.w,
                  height: 10.h,
                  decoration: BoxDecoration(
                    color: _shimmerChildColor,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 40.w,
            height: 10.h,
            decoration: BoxDecoration(
              color: _shimmerChildColor,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shimmer loader for song/music lists.
class ShimmerSongListLoader extends StatelessWidget {
  const ShimmerSongListLoader({super.key, this.itemCount = 8});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: _shimmerBaseColor,
      highlightColor: _shimmerHighlightColor,
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        itemBuilder: (context, index) => const ShimmerSongItem(),
      ),
    );
  }
}
