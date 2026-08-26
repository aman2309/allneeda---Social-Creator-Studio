import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import 'effects_bottom_sheet.dart';
import 'recent_effects_manager.dart';

class RecentEffectsBottomSheet extends StatelessWidget {
  const RecentEffectsBottomSheet({super.key});

  static Future<EffectItem?> show(BuildContext context) {
    return showModalBottomSheet<EffectItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const RecentEffectsBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final effects = RecentEffectsManager.instance.items;

    return SafeArea(
      child: Container(
        height: .90.sh,
        decoration: BoxDecoration(
          color: const Color(0xff101010),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
        ),
        child: Column(
          children: [
            SizedBox(height: 10.h),

            Container(
              width: 50.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(100),
              ),
            ),

            SizedBox(height: 20.h),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 24.sp,
                    ),
                  ),

                  SizedBox(width: 16.w),

                  Text(
                    "Recently used",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 22.sp,
                    ),
                  ),

                  const Spacer(),

                  if (effects.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        RecentEffectsManager.instance.clear();

                        Navigator.pop(context);
                      },

                      child: Text(
                        "Clear",
                        style: GoogleFonts.poppins(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            Divider(color: Colors.white10, height: 30.h),

            Expanded(
              child: effects.isEmpty
                  ? Center(
                      child: Text(
                        "No Recently Used Effects",
                        style: GoogleFonts.poppins(
                          color: Colors.white54,
                          fontSize: 16.sp,
                        ),
                      ),
                    )
                  : GridView.builder(
                      padding: EdgeInsets.symmetric(
                        horizontal: 18.w,
                        vertical: 10.h,
                      ),

                      itemCount: effects.length,

                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 12.w,
                        mainAxisSpacing: 16.h,
                        childAspectRatio: .68,
                      ),

                      itemBuilder: (_, index) {
                        final effect = effects[index];

                        return GestureDetector(
                          onTap: () {
                            Navigator.pop(context, effect);
                          },

                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),

                                child: Image.asset(
                                  effect.imagePath,

                                  width: 84.w,

                                  height: 84.w,

                                  fit: BoxFit.cover,

                                  errorBuilder: (_, __, ___) => Container(
                                    width: 84.w,

                                    height: 84.w,

                                    color: Colors.grey.shade800,
                                  ),
                                ),
                              ),

                              SizedBox(height: 5.h),

                              Text(
                                effect.name,

                                maxLines: 1,

                                overflow: TextOverflow.ellipsis,

                                style: GoogleFonts.poppins(
                                  color: Colors.white,

                                  fontSize: 11.sp,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
