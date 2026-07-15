import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/detail/details_widget/statistics_graph.dart';


class RatingWidget extends StatelessWidget {
  const RatingWidget({
    super.key,
    required this.starCounts,
  });

  /// key = star
  /// value = votes
  ///
  /// {
  /// 5:50,
  /// 4:20,
  /// 3:12,
  /// 2:2,
  /// 1:0
  /// }

  final Map<int,int> starCounts;

  @override
  Widget build(BuildContext context) {

    final total =
    starCounts.values.fold(0, (a,b)=>a+b);

    return Column(

      crossAxisAlignment:
      CrossAxisAlignment.start,

      children: [

        for(int star=5;star>=1;star--)
          Padding(
            padding: EdgeInsets.only(bottom:16.h),

            child: _RatingRow(

              star: star,

              value: starCounts[star] ?? 0,

              total: total,
            ),
          ),

        SizedBox(height:30.h),

        Text(
          "Views statistics",

          style: GoogleFonts.poppins(

            color: Colors.white,

            fontWeight: FontWeight.w700,

            fontSize:26.sp,
          ),
        ),

        SizedBox(height:20.h),

        const StatisticsGraphWidget(),
      ],
    );
  }
}
class _RatingRow extends StatelessWidget {

  final int star;

  final int value;

  final int total;

  const _RatingRow({

    required this.star,

    required this.value,

    required this.total,
  });

  @override
  Widget build(BuildContext context) {

    final percent =
    total==0 ? 0 :
    value/total;

    return Row(
      children: [

        Icon(
          Icons.star,
          color: Colors.amber,
          size:24.sp,
        ),

        SizedBox(width:8.w),

        SizedBox(
          width:38.w,
          child: Text(
            "$star.0",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize:17.sp,
            ),
          ),
        ),

        SizedBox(width:12.w),
        Expanded(
          child: ClipRRect(
            borderRadius:
            BorderRadius.circular(20.r),
            child: LinearProgressIndicator(
              value: percent.toDouble(),
              minHeight:8.h,
              backgroundColor:
              const Color(0xff3B3B3B),
              valueColor:
              const AlwaysStoppedAnimation(
                Colors.white,
              ),
            ),
          ),
        ),

        SizedBox(width:18.w),

        SizedBox(
          width:28.w,
          child: Text(
            "$value",
            textAlign: TextAlign.end,
            style: GoogleFonts.poppins(
              color: Colors.grey,
              fontSize:18.sp,
            ),
          ),
        ),
      ],
    );
  }
}