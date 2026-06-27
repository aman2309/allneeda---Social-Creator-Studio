import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/live_gift_model.dart';
import 'package:provider/provider.dart';

import '../../../features/live/presentation/providers/live_goal_provider.dart';

class LiveGiftSelectionBottomSheet extends StatelessWidget {
  const LiveGiftSelectionBottomSheet({super.key});

  static Future<bool?> show(BuildContext context) async {
    final provider = context.read<LiveGoalProvider>();

    if (provider.gifts.isEmpty) {
      await provider.loadGifts();
    }

    if (!context.mounted) return false;

    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return ChangeNotifierProvider.value(
          value: provider,
          child: const LiveGiftSelectionBottomSheet(),
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return Consumer<LiveGoalProvider>(
      builder: (_, provider, __) {
        return Container(
          height: .82.sh,
          decoration: BoxDecoration(
            color: const Color(0xff1E1E1E),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28.r),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [

                SizedBox(height: 14.h),

                Container(
                  width: 56.w,
                  height: 5.h,
                  decoration: BoxDecoration(
                    color: const Color(0xff4A4A4A),
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                ),

                SizedBox(height: 24.h),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    children: [

                      InkWell(
                        borderRadius: BorderRadius.circular(30.r),
                        onTap: (){
                          Navigator.pop(context);
                        },
                        child: Padding(
                          padding: EdgeInsets.all(6.w),
                          child: Icon(
                            Icons.arrow_back_ios_new,
                            color: Colors.white,
                            size: 22.sp,
                          ),
                        ),
                      ),

                      SizedBox(width: 10.w),

                      Text(
                        "Add gift",
                        style: GoogleFonts.beVietnamPro(
                          color: Colors.white,
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 18.h),

                Divider(
                  color: Colors.white.withOpacity(.08),
                  height: 1,
                ),

                Expanded(

                  child: provider.isLoading

                      ? const Center(
                    child: CircularProgressIndicator(),
                  )

                      : GridView.builder(

                    padding: EdgeInsets.fromLTRB(
                      8.w,
                      8.h,
                      8.w,
                      8.h,
                    ),

                    itemCount: provider.gifts.length,

                    gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(

                      crossAxisCount: 4,

                      crossAxisSpacing: 10.w,

                      mainAxisSpacing: 12.h,

                      childAspectRatio: .60,

                    ),

                    itemBuilder: (_, index) {

                      final gift = provider.gifts[index];

                      final selected =
                          provider.selectedGift?.id ==
                              gift.id;

                      return _giftItem(
                        gift,
                        selected,
                        provider,
                      );

                    },
                  ),
                ),

                Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF161616),
                    border: Border(
                      top: BorderSide(
                        color: Color(0xFF2B2B2B),
                      ),
                    ),
                  ),
                  padding: EdgeInsets.fromLTRB(
                    18.w,
                    16.h,
                    18.w,
                    20.h,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      /// Quantity
                      SizedBox(
                        height: 42.h,
                        child: ListView.separated(
                          shrinkWrap: true,
                          scrollDirection: Axis.horizontal,
                          itemCount: provider.quantities.length,
                          separatorBuilder: (_, __) => SizedBox(width: 10.w),
                          itemBuilder: (_, index) {

                            final qty = provider.quantities[index];

                            final selected =
                                provider.selectedQuantity == qty;

                            return InkWell(
                              borderRadius: BorderRadius.circular(12.r),
                              onTap: () {
                                provider.selectQuantity(qty);
                              },
                              child: AnimatedContainer(
                                duration:
                                const Duration(milliseconds: 180),
                                width: 58.w,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF111111),
                                  borderRadius:
                                  BorderRadius.circular(12.r),
                                  border: Border.all(
                                    color: selected
                                        ? const Color(0xFFF9246B)
                                        : Colors.transparent,
                                    width: 1.3,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  "$qty",
                                  style: GoogleFonts.beVietnamPro(
                                    color: selected
                                        ? const Color(0xFFF9246B)
                                        : Colors.white70,
                                    fontSize: 17.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      SizedBox(height: 22.h),

                      /// Confirm
                      SizedBox(
                        width: double.infinity,
                        height: 52.h,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius:
                            BorderRadius.circular(30.r),
                            gradient: const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [

                                Color(0xFF299FF1),

                                Color(0xFFB33BC2),

                                Color(0xFFF9246B),

                              ],
                            ),
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                              Colors.transparent,
                              shadowColor:
                              Colors.transparent,
                              elevation: 0,
                              shape:
                              RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(
                                  30.r,
                                ),
                              ),
                            ),
                            onPressed:
                            provider.selectedGift == null
                                ? null
                                : () {

                              Navigator.pop(context);

                            },
                            child: Text(
                              "Confirm",
                              style:
                              GoogleFonts.beVietnamPro(
                                color: Colors.white,
                                fontSize: 18.sp,
                                fontWeight:
                                FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
  Widget _giftItem(
      LiveGiftModel gift,
      bool selected,
      LiveGoalProvider provider,
      ) {
    return GestureDetector(
      onTap: () {
        provider.selectGift(gift);
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          children: [

            SizedBox(height: 12.h),

            SizedBox(
              height: 42.h,
              child: gift.imageUrl != null &&
                  gift.imageUrl!.isNotEmpty
                  ? Image.network(
                gift.imageUrl!,
                fit: BoxFit.contain,
              )
                  : Text(
                gift.emoji,
                style: TextStyle(
                  fontSize: 34.sp,
                ),
              ),
            ),

            SizedBox(height: 10.h),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w),
              child: Text(
                gift.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: GoogleFonts.beVietnamPro(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            SizedBox(height: 3.h),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                Image.asset(
                  "assets/icons/live/coin.png",
                  width: 14.w,
                  height: 14.w,
                ),

                SizedBox(width: 4.w),

                Text(
                  gift.coinCost.toString(),
                  style: GoogleFonts.beVietnamPro(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),

            const Spacer(),

            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: double.infinity,
              height: 24.h,
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFFF9246B)
                    : Colors.transparent,
                borderRadius: BorderRadius.all(
                 Radius.circular(12)
                ),
              ),
              alignment: Alignment.center,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: selected ? 1 : 0,
                child: Text(
                  "Selected",
                  style: GoogleFonts.beVietnamPro(
                    color: Colors.white,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}