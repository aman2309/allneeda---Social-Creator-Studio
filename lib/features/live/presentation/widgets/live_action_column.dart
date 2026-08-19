import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// A small icon-over-label control used in the live viewer's action bar and
/// moderator toolbar (mute, camera, flip, leave, gifts, share, etc.).
class LiveActionColumn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Listenable? listenable;
  final Color iconColor;
  final bool enabled;

  const LiveActionColumn({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.listenable,
    this.iconColor = Colors.white,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 33.w,
          height: 33.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: enabled
                ? Colors.white.withOpacity(0.12)
                : Colors.white.withOpacity(0.05),
          ),
          child: Icon(
            icon,
            color: enabled ? iconColor : iconColor.withOpacity(0.3),
            size: 18.w,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          label,
          style: AppTypography.overline.copyWith(
            color: enabled ? Colors.white : Colors.white.withOpacity(0.3),
            fontSize: 11.sp,
          ),
        ),
      ],
    );
    if (listenable != null) {
      return GestureDetector(
        onTap: enabled ? onTap : null,
        child: ListenableBuilder(
          listenable: listenable!,
          builder: (context, _) => content,
        ),
      );
    }
    return GestureDetector(onTap: enabled ? onTap : null, child: content);
  }
}
