import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/recent_effects_manager.dart';

import 'effects_bottom_sheet.dart';

class EffectSearchBottomSheet extends StatefulWidget {
  final List<EffectItem> effects;

  const EffectSearchBottomSheet({
    super.key,
    required this.effects,
  });

  static Future<EffectItem?> show(
      BuildContext context, {
        required List<EffectItem> effects,
      }) {
    return showModalBottomSheet<EffectItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EffectSearchBottomSheet(
        effects: effects,
      ),
    );
  }

  @override
  State<EffectSearchBottomSheet> createState() =>
      _EffectSearchBottomSheetState();
}

class _EffectSearchBottomSheetState
    extends State<EffectSearchBottomSheet> {
  late List<EffectItem> filtered;

  final controller = TextEditingController();

  @override
  void initState() {
    super.initState();

    filtered = widget.effects;

    controller.addListener(_search);
  }

  void _search() {
    final keyword = controller.text.trim().toLowerCase();

    setState(() {
      if (keyword.isEmpty) {
        filtered = widget.effects;
      } else {
        filtered = widget.effects.where((e) {
          return e.name.toLowerCase().contains(keyword);
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: .90.sh,
        decoration: BoxDecoration(
          color: const Color(0xff101010),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(30.r),
          ),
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

            Row(
              children: [

                SizedBox(width: 16.w),

                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                  ),
                ),

                SizedBox(width: 14.w),

                Text(
                  "Search effect",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            SizedBox(height: 20.h),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              child: TextField(
                controller: controller,
                style: const TextStyle(color: Colors.white),
                cursorColor: Colors.white,
                decoration: InputDecoration(
                  hintText: "Search effect",
                  hintStyle: const TextStyle(
                    color: Colors.white54,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Colors.white,
                  ),
                  filled: true,
                  fillColor: const Color(0xff181818),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(.08),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(
                      color: Colors.white30,
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(height: 18.h),

            Expanded(
              child: ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (_, index) {

                  final effect = filtered[index];

                  return ListTile(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 18.w,
                      vertical: 6.h,
                    ),
                    onTap: () {
                      RecentEffectsManager.instance.add(effect);

                      Navigator.pop(context, effect);
                    },

                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        effect.imagePath,
                        width: 58.w,
                        height: 58.w,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return Container(
                            width: 58.w,
                            height: 58.w,
                            color: Colors.grey.shade700,
                          );
                        },
                      ),
                    ),

                    title: Text(
                      effect.name,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 17.sp,
                      ),
                    ),

                    subtitle: Row(
                      children: [

                        Icon(
                          Icons.play_arrow,
                          color: Colors.white70,
                          size: 18.sp,
                        ),

                        SizedBox(width: 4.w),

                        Text(
                          "22.3K",
                          style: GoogleFonts.poppins(
                            color: Colors.white54,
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