import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

/// Main tab bar at the bottom with Post, Templates, Live tabs + optional media picker
class SocialMainTabBar extends StatelessWidget {
  const SocialMainTabBar({
    super.key,
    required this.selectedIndex,
    required this.onTabTap,
    this.trailing,
  });

  final int selectedIndex;
  final ValueChanged<int> onTabTap;
  final Widget? trailing;

  static const List<String> _tabs = ['POST', 'TEMPLATES', 'LIVE'];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60.h,
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(
          top: BorderSide(
            color: Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (int i = 0; i < _tabs.length; i++)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => onTabTap(i),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        height: double.infinity,
                        alignment: Alignment.center,
                        child: Text(
                          _tabs[i],
                          style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: selectedIndex == i
                                ? Colors.white
                                : Colors.white.withOpacity(0.5),
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[
            SizedBox(width: 8.w),
            trailing!,
            SizedBox(width: 12.w),
          ],
        ],
      ),
    );
  }
}
