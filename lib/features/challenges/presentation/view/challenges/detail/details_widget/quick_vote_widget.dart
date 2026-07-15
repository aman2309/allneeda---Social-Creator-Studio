import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/detail/details_widget/statistics_graph.dart';

import '../../../../../models/my_challenge_model.dart';

class QuickVoteWidget extends StatelessWidget {
  const QuickVoteWidget({
    super.key,
    required this.options,
    required this.totalVotes,
  });

  final List<ChallengeOption> options;
  final int totalVotes;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        SizedBox(
          height: 165.h,
          child: Row(
            children: List.generate(
              options.length,
                  (index) {

                final option = options[index];

                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index == options.length - 1
                          ? 0
                          : 12.w,
                    ),
                    child: _VoteCard(
                      option: option,
                      totalVotes: totalVotes,
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        SizedBox(height: 28.h),

        const Text(
          "Views statistics",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 26,
          ),
        ),

        SizedBox(height: 20.h),

        const StatisticsGraphWidget(),
      ],
    );
  }
}
class _VoteCard extends StatelessWidget {

  const _VoteCard({
    required this.option,
    required this.totalVotes,
  });

  final ChallengeOption option;
  final int totalVotes;

  @override
  Widget build(BuildContext context) {

    final percent = totalVotes == 0
        ? 0
        : ((option.voteCount / totalVotes) * 100).round();

    return Container(

      padding: EdgeInsets.all(18.w),

      decoration: BoxDecoration(

        color: const Color(0xff171717),

        borderRadius: BorderRadius.circular(20.r),

        border: Border.all(
          color: const Color(0xff303030),
        ),
      ),

      child: Column(

        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          Row(
            children: [

              Icon(
                _icon(),
                color: _color(),
                size: 23.sp,
              ),

              SizedBox(width: 8.w),

              Expanded(
                child: Text(
                  option.text,
                  maxLines: 1,
                  overflow:
                  TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const Spacer(),

          Text(
            "${option.voteCount} votes",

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

  Color _color() {

    switch (option.text.toLowerCase()) {

      case "yes":
        return Colors.green;

      case "no":
        return Colors.red;

      default:
        return Colors.white;
    }
  }

  IconData _icon() {

    switch (option.text.toLowerCase()) {

      case "yes":
        return Icons.check_circle;

      case "no":
        return Icons.cancel;

      default:
        return Icons.more_horiz;
    }
  }
}