import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

/// Main Bottom Tab Bar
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

  static const List<String> _tabs = [
    'POST',
    'TEMPLATES',
    'CHALLENGES',
    'LIVE',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58.h,
      padding: EdgeInsets.symmetric(
        horizontal: 8.w,
        vertical: 10.h,
      ),
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(
          top: BorderSide(
            color: Colors.white.withOpacity(.08),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Container(
                height: 45.h,
                decoration: BoxDecoration(
                  color: const Color(0xff111111),
                  borderRadius: BorderRadius.circular(30.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Row(
                  children: List.generate(
                    _tabs.length,
                        (index) {
                      final selected = selectedIndex == index;
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onTabTap(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: EdgeInsets.symmetric(
                            horizontal: 4.w,
                            vertical: 4.h,
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w, // <-- width increase
                            vertical: 4.h,
                          ),
                          constraints: BoxConstraints(
                            minWidth: 80.w, // <-- minimum tab width
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xffFF2E7A)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(24.r),
                            border: selected
                                ? null
                                : Border.all(
                              color: Colors.white.withOpacity(.12),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _tabs[index],
                            maxLines: 1,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13.sp,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          if (trailing != null) ...[
            SizedBox(width: 10.w),
            trailing!,
          ],
        ],
      ),
    );
  }
}
