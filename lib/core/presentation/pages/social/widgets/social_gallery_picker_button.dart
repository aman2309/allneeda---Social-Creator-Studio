import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart'
    show AddImageBottomSheet;

/// Gallery picker button for post creation - opens AddImageBottomSheet.
/// Per Figma: shown in bottom row, right side (no recent items).
class SocialGalleryPickerButton extends StatelessWidget {
  const SocialGalleryPickerButton({
    super.key,
    this.size = 51,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    final s = size.r;
    return GestureDetector(
      onTap: () async {
        try {
          await AddImageBottomSheet.show(
            context,
            shouldNavigate: true,
          );
        } catch (e) {
          debugPrint('Error opening gallery bottom sheet: $e');
        }
      },
      child: Container(
        width: s,
        height: s,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.23),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Center(
          child: Icon(
            Icons.add_photo_alternate,
            color: Colors.white,
            size: 24.w,
          ),
        ),
      ),
    );
  }
}
