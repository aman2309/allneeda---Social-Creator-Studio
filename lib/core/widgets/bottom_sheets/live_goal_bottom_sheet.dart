import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/live_gift_selection_bottom_sheet.dart';
import 'package:provider/provider.dart';

import '../../di/injection_container.dart';
import '../../../features/live/presentation/providers/live_goal_provider.dart';

class LiveGoalBottomSheet extends StatefulWidget {
  const LiveGoalBottomSheet({
    super.key,
    required this.liveId,
  });

  final String liveId;

  static Future<void> show(
      BuildContext context, {
        required String liveId,
      }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return ChangeNotifierProvider(
          create: (_) => sl<LiveGoalProvider>(),
          child: LiveGoalBottomSheet(
            liveId: liveId,
          ),
        );
      },
    );
  }

  @override
  State<LiveGoalBottomSheet> createState() =>
      _LiveGoalBottomSheetState();
}
class _LiveGoalBottomSheetState
    extends State<LiveGoalBottomSheet> {

  late LiveGoalProvider provider;
  @override
  void initState() {
    super.initState();

    provider = context.read<LiveGoalProvider>();

    WidgetsBinding.instance.addPostFrameCallback((_) async {

      await provider.loadGifts();

      await provider.loadGoal(widget.liveId);

    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LiveGoalProvider>(
      builder: (_, provider, __) {
        return Container(
          height: 0.70.sh,
          decoration: BoxDecoration(
            color: const Color(0xFF121212),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(30.r),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [

                /// HEADER
                _buildHeader(),

                Divider(
                  color: const Color(0xff2B2B2B),
                  height: 1,
                ),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      12.w,
                      8.h,
                      12.w,
                      0.h,
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [

                        /// DESCRIPTION
                        _buildDescriptionSection(
                          provider,
                        ),

                        SizedBox(height: 10.h),

                        /// GIFT
                        provider.currentGoal == null
                            ? _buildAddGiftButton(
                          provider,
                        )
                            : _buildSelectedGoalCard(
                          provider,
                        ),

                        SizedBox(height: 12.h),

                        /// TOGGLE
                        _buildAutoGoalSection(
                          provider,
                        ),
                        SizedBox(height: 12.h),

                        /// BUTTON
                        _buildBottomButton(
                          provider,
                        ),
                      ],
                    ),
                  ),
                ),


              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24.w,
        10.h,
        18.w,
        0,
      ),
      child: Column(
        children: [

          /// Drag Handle
          Center(
            child: Container(
              width: 68.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: const Color(0xFF4A4A4A),
                borderRadius: BorderRadius.circular(100.r),
              ),
            ),
          ),

          SizedBox(height: 22.h),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [

                    Text(
                      "Your LIVE goal",
                      style: GoogleFonts.beVietnamPro(
                        color: Colors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),

                    SizedBox(height: 8.h),

                    Text(
                      "The goal will expire in 4 hours.",
                      style: GoogleFonts.beVietnamPro(
                        color: const Color(0xFF8B8B8B),
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),

              InkWell(
                borderRadius:
                BorderRadius.circular(30.r),
                onTap: () {
                  Navigator.pop(context);
                },
                child: Padding(
                  padding: EdgeInsets.all(6.w),
                  child: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 30.sp,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 18.h),
        ],
      ),
    );
  }

  Widget _buildDescriptionSection(
      LiveGoalProvider provider,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          "Describe your goal",
          style: GoogleFonts.beVietnamPro(
            color: Colors.white,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),

        SizedBox(height: 8.h),

        Container(
          height: 70.h,
          decoration: BoxDecoration(
            color: const Color(0xFF1B1B1B),
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: const Color(0xFF353535),
              width: 1,
            ),
          ),
          child: TextField(
            controller: provider.descriptionController,
            expands: true,
            maxLines: null,
            minLines: null,
            textAlignVertical: TextAlignVertical.top,
            cursorColor: Colors.white,
            style: GoogleFonts.beVietnamPro(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.w400,
              height: 1.35,
            ),
            decoration: InputDecoration(
              hintText:
              "Help me to achieve my first goal and I will sing a song for you guys.",
              hintStyle: GoogleFonts.beVietnamPro(
                color: const Color(0xFF8D8D8D),
                fontSize: 16.sp,
                fontWeight: FontWeight.w400,
                height: 1.35,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.fromLTRB(
                18.w,
                18.h,
                18.w,
                18.h,
              ),
            ),
          ),
        ),

        SizedBox(height: 12.h),

        Text(
          "Manage your goal",
          style: GoogleFonts.beVietnamPro(
            color: Colors.white,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),

        SizedBox(height: 8.h),
      ],
    );
  }


  Widget _buildAddGiftButton(
      LiveGoalProvider provider,
      ) {
    final selectedGift = provider.selectedGift;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22.r),
        splashColor: Colors.white10,
        highlightColor: Colors.transparent,
        onTap: () async {
          final changed =
          await LiveGiftSelectionBottomSheet.show(context);

          if (!mounted) return;

          if (changed == true) {
            setState(() {});
          }
        },
        child: Container(
          width: double.infinity,
          height: 80.h,
          decoration: BoxDecoration(
            color: const Color(0xFF171717),
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(
              color: const Color(0xFF353535),
            ),
          ),
          child: selectedGift == null
              ? Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  CupertinoIcons.add,
                  color: const Color(0xFFBDBDBD),
                  size: 28.sp,
                ),
                SizedBox(width: 14.w),
                Text(
                  "Add a gift",
                  style: GoogleFonts.beVietnamPro(
                    color: const Color(0xFFBDBDBD),
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          )
              : Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            child: Row(
              children: [
                Text(
                  selectedGift.emoji,
                  style: TextStyle(fontSize: 30.sp),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Text(
                    selectedGift.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.beVietnamPro(
                      color: Colors.white,
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.edit_outlined,
                  color: Colors.white70,
                  size: 22.sp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildSelectedGoalCard(
      LiveGoalProvider provider,
      ) {
    final goal = provider.currentGoal!;

    return Container(
      width: double.infinity,
      height: 80.h,
      padding: EdgeInsets.symmetric(
        horizontal: 14.w,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(
          color: const Color(0xFF353535),
        ),
      ),
      child: Row(
        children: [

          /// Rocket
          SizedBox(
            width: 44.w,
            child: Center(
              child: Text(
                goal.emoji,
                style: TextStyle(
                  fontSize: 34.sp,
                ),
              ),
            ),
          ),

          SizedBox(width: 12.w),

          /// Name + Count Pill
          Expanded(
            child: Container(
              height: 58.h,
              padding: EdgeInsets.symmetric(
                horizontal: 18.w,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF232323),
                borderRadius: BorderRadius.circular(18.r),
              ),
              child: Row(
                children: [

                  Expanded(
                    child: Text(
                      goal.giftName,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.beVietnamPro(
                        color: Colors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  Text(
                    "${goal.currentQuantity}/${goal.targetQuantity}",
                    style: GoogleFonts.beVietnamPro(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(width: 16.w),

          /// Edit
          InkWell(
            borderRadius: BorderRadius.circular(30.r),
            onTap: () async {

              provider.selectedGift =
                  provider.gifts.firstWhere(
                        (e) => e.id == goal.giftId,
                  );

              provider.descriptionController.text =
                  goal.description;

              provider.selectedQuantity =
                  goal.targetQuantity;

              provider.notifyListeners();

              await LiveGiftSelectionBottomSheet.show(
                context,
              );

              if (mounted) {
                setState(() {});
              }
            },
            child: SizedBox(
              width: 34.w,
              height: 34.w,
              child: Icon(
                CupertinoIcons.pencil,
                color: Colors.white,
                size: 24.sp,
              ),
            ),
          ),

          SizedBox(width: 14.w),

          /// Delete
          InkWell(
            borderRadius: BorderRadius.circular(30.r),
            onTap: () async {

              final ok = await provider.deleteGoal(
                widget.liveId,
              );

              if (!mounted) return;

              if (ok) {

                provider.currentGoal = null;
                provider.selectedGift = null;

                provider.notifyListeners();

                setState(() {});
              }
            },
            child: SizedBox(
              width: 34.w,
              height: 34.w,
              child: Icon(
                CupertinoIcons.delete,
                color: Colors.white,
                size: 24.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAutoGoalSection(
      LiveGoalProvider provider,
      ) {
    return Container(
      padding: EdgeInsets.symmetric(
        // horizontal: 8.w,
        vertical: 18.h,
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [

                Text(
                  "Add this LIVE goal automatically",
                  style: GoogleFonts.beVietnamPro(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: 8.h),

                Text(
                  "This goal will automatically be added every time you start a LIVE.",
                  style: GoogleFonts.beVietnamPro(
                    color: const Color(0xFF8D8D8D),
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 16.w),

          Transform.scale(
            scale: .9,
            child: Switch.adaptive(
              value: provider.autoAdd,
              onChanged: provider.toggleAutoAdd,
              activeColor: Colors.white,
              activeTrackColor: const Color(0xFF2ECC71),
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: const Color(0xFF5A5A5A),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildBottomButton(
      LiveGoalProvider provider,
      ) {
    return SafeArea(
      top: false,
      child: Container(

        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          border: Border(
            top: BorderSide(
              color: const Color(0xFF2C2C2C),
            ),
          ),
        ),
        child: SizedBox(
          width: double.infinity,
          height: 56.h,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30.r),
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xFF299FF1),
                  Color(0xFFB33BC2),
                  Color(0xFFF9246B),
                ],
                stops: [
                  0.0,
                  0.52,
                  1.0,
                ],
              ),
            ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                elevation: 0,
                minimumSize: Size(double.infinity, 52.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.r),
                ),
              ),
              onPressed: provider.isSaving
                  ? null
                  : () async {

                final ok =
                provider.currentGoal == null
                    ? await provider.createGoal(
                  widget.liveId,
                )
                    : await provider.updateGoal(
                  widget.liveId,
                );

                if (!mounted) return;

                if (ok) {
                  Navigator.pop(context);
                }
              },
              child: provider.isSaving
                  ? SizedBox(
                width: 22.w,
                height: 22.w,
                child:
                const CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
                  : Text(
                provider.currentGoal == null
                    ? "Confirm"
                    : "Update",
                style: GoogleFonts.beVietnamPro(
                  color: Colors.white,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
