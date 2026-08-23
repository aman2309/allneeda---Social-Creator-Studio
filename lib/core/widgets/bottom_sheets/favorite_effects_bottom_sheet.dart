import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/recent_effects_manager.dart';

import 'effects_bottom_sheet.dart';

class FavoriteEffectsBottomSheet extends StatelessWidget {
  final List<EffectItem> effects;

  const FavoriteEffectsBottomSheet({super.key, required this.effects});

  static Future<EffectItem?> show(
    BuildContext context, {
    required List<EffectItem> effects,
  }) {
    return showModalBottomSheet<EffectItem>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => FavoriteEffectsBottomSheet(effects: effects),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: .75.sh,
        decoration: BoxDecoration(
          color: const Color(0xff101010),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
        ),
        child: Column(
          children: [
            SizedBox(height: 12.h),

            Container(
              width: 50.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(50),
              ),
            ),

            SizedBox(height: 18.h),

            Row(
              children: [
                SizedBox(width: 16.w),

                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(Icons.arrow_back, color: Colors.white),
                ),

                SizedBox(width: 14.w),

                Text(
                  "Saved effect",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            SizedBox(height: 10.h),
            Divider(color: Colors.grey),
            SizedBox(height: 10.h),

            Expanded(
              child: effects.isEmpty
                  ? Center(
                      child: Text(
                        "Saved effects",
                        style: GoogleFonts.poppins(
                          color: Colors.white54,
                          fontSize: 12.sp,
                        ),
                      ),
                    )
                  : GridView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 18.w),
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
                            RecentEffectsManager.instance.add(effect);

                            Navigator.pop(context, effect);
                          },
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),

                                child: Image.asset(
                                  effect.imagePath,
                                  width: 82.w,
                                  height: 82.w,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 82.w,
                                    height: 82.w,
                                    color: Colors.grey.shade700,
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
