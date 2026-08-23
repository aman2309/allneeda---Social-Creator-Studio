import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/recent_search_item.dart';

class RecentSearchWidget extends StatelessWidget {
  final List<RecentSearchItem> items;
  final Function(String) onSelected;
  final Function(int) onDelete;
  final VoidCallback onClearAll;

  const RecentSearchWidget({
    super.key,
    required this.items,
    required this.onSelected,
    required this.onDelete,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Recent searches",
                style: GoogleFonts.sora(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18.sp,
                ),
              ),
              GestureDetector(
                onTap: onClearAll,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(100.r),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Text(
                    "Clear all",
                    style: GoogleFonts.sora(
                      color: Colors.white,
                      fontSize: 13.sp,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length > 5 ? 5 : items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return InkWell(
              onTap: () => onSelected(item.keyword),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Row(
                  children: [
                    const Icon(Icons.history, color: Colors.white38, size: 20),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Text(
                        item.keyword,
                        style: GoogleFonts.sora(
                          color: Colors.white,
                          fontSize: 15.sp,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => onDelete(item.searchId),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white38,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
