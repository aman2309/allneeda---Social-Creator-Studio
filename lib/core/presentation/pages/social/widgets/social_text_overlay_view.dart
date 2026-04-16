import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';

/// Widget for displaying and managing text overlays with dragging functionality
class SocialTextOverlayView extends StatelessWidget {
  const SocialTextOverlayView({
    super.key,
    required this.overlays,
    required this.onOverlayUpdated,
    required this.onOverlayDeleted,
    required this.onOverlayEdit,
    this.isDragging = false,
    this.isNearDelete = false,
  });

  final List<SocialTextOverlayItem> overlays;
  final ValueChanged<SocialTextOverlayItem> onOverlayUpdated;
  final ValueChanged<String> onOverlayDeleted;
  final ValueChanged<SocialTextOverlayItem> onOverlayEdit;
  final bool isDragging;
  final bool isNearDelete;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Text overlays for capture (invisible, inside RepaintBoundary)
        for (final item in overlays)
          Positioned(
            top: item.position.dy,
            left: item.position.dx,
            child: Opacity(
              opacity: 0,
              child: _buildOverlayText(item),
            ),
          ),
        // Interactive text overlays (visible, draggable)
        for (final item in overlays)
          Positioned(
            top: item.position.dy,
            left: item.position.dx,
            child: _buildDraggableOverlay(context, item),
          ),
      ],
    );
  }

  Widget _buildOverlayText(SocialTextOverlayItem item) {
    return Container(
      padding: item.hasBackground
          ? EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h)
          : EdgeInsets.zero,
      decoration: item.hasBackground
          ? BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12.r),
            )
          : null,
      child: Text(
        item.isUppercase ? item.text.toUpperCase() : item.text,
        textAlign: item.alignment,
        style: GoogleFonts.poppins(
          color: item.color,
          fontSize: item.fontSize.sp,
          fontWeight: item.fontWeight,
          fontStyle: item.fontStyle,
        ),
      ),
    );
  }

  Widget _buildDraggableOverlay(
    BuildContext context,
    SocialTextOverlayItem item,
  ) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (!isDragging) {
          onOverlayEdit(item);
        }
      },
      onPanStart: (_) {
        // Dragging state is managed by parent
      },
      onPanUpdate: (details) {
        final size = MediaQuery.of(context).size;
        final newDx = (item.position.dx + details.delta.dx).clamp(
          0.0,
          size.width - 100,
        );
        final newDy = (item.position.dy + details.delta.dy).clamp(
          0.0,
          size.height - 100,
        );
        onOverlayUpdated(item.copyWith(position: Offset(newDx, newDy)));
      },
      onPanEnd: (_) {
        final size = MediaQuery.of(context).size;
        if (item.position.dy > size.height * 0.8) {
          onOverlayDeleted(item.id);
        }
      },
      child: Container(
        padding: item.hasBackground
            ? EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h)
            : EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        decoration: item.hasBackground
            ? BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12.r),
              )
            : null,
        child: Text(
          item.isUppercase ? item.text.toUpperCase() : item.text,
          textAlign: item.alignment,
          style: GoogleFonts.poppins(
            color: item.color,
            fontSize: item.fontSize.sp,
            fontWeight: item.fontWeight,
            fontStyle: item.fontStyle,
          ),
        ),
      ),
    );
  }
}

/// Delete indicator shown when dragging overlay near bottom
class SocialTextOverlayDeleteIndicator extends StatelessWidget {
  const SocialTextOverlayDeleteIndicator({
    super.key,
    required this.isVisible,
    required this.isNearDelete,
  });

  final bool isVisible;
  final bool isNearDelete;

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();

    return Positioned(
      left: 0,
      right: 0,
      bottom: 20.h,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: isNearDelete
                ? Colors.red.withOpacity(0.95)
                : Colors.black.withOpacity(0.8),
            borderRadius: BorderRadius.circular(25.r),
            boxShadow: [
              BoxShadow(
                color: isNearDelete
                    ? Colors.red.withOpacity(0.5)
                    : Colors.black.withOpacity(0.3),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.delete_outline,
                color: Colors.white,
                size: 24.w,
              ),
              SizedBox(width: 8.w),
              Text(
                'Delete',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
