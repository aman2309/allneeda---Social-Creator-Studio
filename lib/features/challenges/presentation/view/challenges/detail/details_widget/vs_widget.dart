import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/features/challenges/models/my_challenge_model.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/detail/details_widget/statistics_graph.dart';


class VsWidget extends StatelessWidget {
  const VsWidget({
    super.key,
    required this.item1,
    required this.item2,
  });

  final VsItem? item1;
  final VsItem? item2;

  @override
  Widget build(BuildContext context) {
    final total =
        (item1?.voteCount ?? 0) + (item2?.voteCount ?? 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Row(
          children: [

            Expanded(
              child: _VsCard(
                item: item1,
                totalVotes: total,
              ),
            ),

            SizedBox(width: 14.w),

            Expanded(
              child: _VsCard(
                item: item2,
                totalVotes: total,
              ),
            ),
          ],
        ),

        SizedBox(height: 28.h),

        Text(
          "Views statistics",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 26.sp,
          ),
        ),

        SizedBox(height: 20.h),

        const StatisticsGraphWidget(),
      ],
    );
  }
}
class _VsCard extends StatelessWidget {
  const _VsCard({
    required this.item,
    required this.totalVotes,
  });

  final VsItem? item;
  final int totalVotes;

  @override
  Widget build(BuildContext context) {

    final votes = item?.voteCount ?? 0;

    final percent = totalVotes == 0
        ? 0
        : ((votes / totalVotes) * 100).round();

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xff171717),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: const Color(0xff2D2D2D),
        ),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [

          CircleAvatar(
            radius: 30.r,
            backgroundColor: Colors.transparent,
            backgroundImage: item?.image != null &&
                item!.image!.isNotEmpty
                ? NetworkImage(item!.image!)
                : null,
            child: item?.image == null ||
                item!.image!.isEmpty
                ? const Icon(
              Icons.image,
              color: Colors.white54,
            )
                : null,
          ),

          SizedBox(height: 14.h),

          Text(
            item?.title ?? "-",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 18.sp,
            ),
          ),

          SizedBox(height: 18.h),

          Text(
            "$votes votes",
            style: GoogleFonts.poppins(
              color: Colors.grey,
              fontSize: 15.sp,
            ),
          ),

          SizedBox(height: 4.h),

          Text(
            "$percent%",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 24.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}