import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StudioBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const StudioBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 86.h,
      decoration: const BoxDecoration(
        color: Colors.black,
        border: Border(top: BorderSide(color: Color(0xFF202020), width: 1)),
      ),
      child: Row(
        children: [
          _NavItem(
            icon: Icons.home_rounded,
            label: 'Home',
            selected: selectedIndex == 0,
            onTap: () => onChanged(0),
          ),

          _NavItem(
            icon: Icons.add_box_outlined,
            label: 'Create',
            selected: selectedIndex == 1,
            onTap: () => onChanged(1),
          ),

          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(2),
              child: Center(
                child: Container(
                  width: 54.w,
                  height: 54.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFFF2190),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    Icons.add,
                    color: const Color(0xFFC23AFF),
                    size: 30.sp,
                  ),
                ),
              ),
            ),
          ),

          _NavItem(
            icon: Icons.monetization_on_outlined,
            label: 'Earn',
            selected: selectedIndex == 3,
            onTap: () => onChanged(3),
          ),

          _NavItem(
            icon: Icons.bar_chart_rounded,
            label: 'Analytics',
            selected: selectedIndex == 4,
            onTap: () => onChanged(4),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 23.sp,
              color: selected ? Colors.white : const Color(0xFF858585),
            ),

            SizedBox(height: 5.h),

            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF858585),
                fontSize: 13.sp,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
