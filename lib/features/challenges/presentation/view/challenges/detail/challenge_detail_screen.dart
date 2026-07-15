import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/detail/details_widget/local_widget.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/detail/details_widget/quick_vote_widget.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/detail/details_widget/rating_widget.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/detail/details_widget/vs_widget.dart';

import '../../../../models/my_challenge_model.dart';
import 'details_widget/opinion_widget.dart';

class ManageChallengeDetailScreen extends StatelessWidget {
  const ManageChallengeDetailScreen({
    super.key,
    required this.challenge,
  });

  final MyChallengeModel challenge;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      body: SafeArea(
        child: Column(
          children: [

            _Header(
              challenge: challenge,
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    _TopChallengeCard(
                      challenge: challenge,
                    ),

                    SizedBox(height: 22.h),

                    _buildDynamicWidget(),

                    SizedBox(height: 30.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicWidget() {
    switch (challenge.reelType) {
      case "QuickVote":
        return QuickVoteWidget(
          options: challenge.options,
          totalVotes: challenge.totalVotes,
        );
      case "VSChallenge":
        return VsWidget(
          item1: challenge.vsItem1,
          item2: challenge.vsItem2,
        );

      case "Rating":
        return RatingWidget(
          starCounts: {
            5:50,
            4:20,
            3:12,
            2:2,
            1:0,
          },
        );

      case "Opinion":
        return OpinionWidget(
          replyCount: challenge.participantCount,
          onTapReplies: () {
            /// Open Opinion Replies Screen
          },
        );

      case "Local":
        return LocalWidget(
          submissionCount: challenge.participantCount,
          winnerSelected: false,
          onTapSubmission: () {

            /// Open Submission Screen

          },
        );

      case "Business":
        return LocalWidget(
          submissionCount: challenge.participantCount,
          winnerSelected: false,
          onTapSubmission: () {

          },
        );

      default:
        return const SizedBox();
    }
  }
}

class _Header extends StatelessWidget {

  final MyChallengeModel challenge;
  const _Header({
    required this.challenge,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58.h,
      padding: EdgeInsets.symmetric(horizontal:16.w),
      child: Row(
        children: [
          InkWell(
            onTap: (){
              Navigator.pop(context);
            },
            child: SizedBox(
              width:40.w,

              child: Icon(
                Icons.arrow_back,
                color: Colors.white,
                size:22.sp,
              ),
            ),
          ),

          Expanded(
            child: Center(
              child: Text(
                "${challenge.challengeType}",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize:18.sp,
                ),
              ),
            ),
          ),

          SizedBox(width:40.w),
        ],
      ),
    );
  }
}
class _TopChallengeCard extends StatelessWidget {
  final MyChallengeModel challenge;
  const _TopChallengeCard({
    required this.challenge,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xff171717),
        borderRadius:
        BorderRadius.circular(18.r),
      ),

      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: SizedBox(
              width: 64.w,
              height: 64.w,
              child: Image.network(
                challenge.coverImage ?? "",
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey.shade300,
                    child: Icon(
                      Icons.image,
                      color: Colors.grey,
                      size: 28.sp,
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: Colors.grey.shade200,
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                },
              ),
            ),
          ),
          SizedBox(width:16.w),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  _title(),
                  maxLines:2,
                  overflow:
                  TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize:18.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height:6.h),

                Text(
                  "Created ${_date()}",
                  style: GoogleFonts.poppins(
                    color: Colors.grey,
                    fontSize:13.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _title(){
    if(challenge.title!=null &&
        challenge.title!.isNotEmpty){
      return challenge.title!;
    }
    if(challenge.question!=null &&
        challenge.question!.isNotEmpty){
      return challenge.question!;
    }

    if(challenge.caption!=null &&
        challenge.caption!.isNotEmpty){
      return challenge.caption!;
    }

    return "Challenge";
  }

  String _date(){

    if(challenge.createdAt==null){
      return "";
    }

    final d=DateTime.parse(challenge.createdAt!);
    return "${d.day}/${d.month}/${d.year}";
  }
}



