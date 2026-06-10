import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../themes/app_typography.dart';
import 'studio_section_card.dart';

/// More Tools section: Account check, Promote, Benefits, Artists.
/// Uses Figma assets only: user_check, fire_solid, star_rounded, music_solid.
class StudioMoreToolsSection extends StatelessWidget {
  const StudioMoreToolsSection({super.key});

  static const List<_ToolItem> _tools = [
    _ToolItem(
      iconPath: 'assets/icons/social/studio/user_check.svg',
      label: 'Account check',
    ),
    _ToolItem(
      iconPath: 'assets/icons/social/studio/fire_solid.svg',
      label: 'Promote',
    ),
    _ToolItem(
      iconPath: 'assets/icons/social/studio/star_rounded.svg',
      label: 'Benefits',
    ),
    _ToolItem(
      iconPath: 'assets/icons/social/studio/music_solid.svg',
      label: 'Artists',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return StudioSectionCard(
      title: 'More Tools',
      onTap: () {
        // TODO: Navigate to more tools
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < _tools.length; i += 2) ...[
            Row(
              children: [
                Expanded(
                  child: _ToolButton(
                    iconPath: _tools[i].iconPath,
                    label: _tools[i].label,
                    onTap: () {},
                  ),
                ),
                if (i + 1 < _tools.length) ...[
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _ToolButton(
                      iconPath: _tools[i + 1].iconPath,
                      label: _tools[i + 1].label,
                      onTap: () {},
                    ),
                  ),
                ],
              ],
            ),
            if (i + 1 < _tools.length) SizedBox(height: 12.h),
          ],
        ],
      ),
    );
  }
}

class _ToolItem {
  const _ToolItem({required this.iconPath, required this.label});

  final String iconPath;
  final String label;
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.iconPath,
    required this.label,
    required this.onTap,
  });

  final String iconPath;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: Colors.white),
        ),
        child: Row(
          children: [
            SvgPicture.asset(
              iconPath,
              width: 24.w,
              height: 24.w,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                label,
                style: AppTypography.labelMedium.copyWith(
                  color: Colors.white,
                  fontSize: 13.sp,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
