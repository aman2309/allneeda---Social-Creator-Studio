import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/features/challenges/models/my_challenge_model.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/detail/challenge_detail_screen.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/widgets/challenge_icon_helper.dart';

class ManageChallengeScreen extends StatefulWidget {
  const ManageChallengeScreen({super.key});

  @override
  State<ManageChallengeScreen> createState() =>
      _ManageChallengeScreenState();
}

class _ManageChallengeScreenState
    extends State<ManageChallengeScreen> {

  final ChallengeController controller =
  Get.put(ChallengeController());


  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchMyChallenges();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      body: SafeArea(
        child: Column(
          children: [

            _Header(),

            Expanded(
              child: Obx(() {

                if (controller.isManageLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (controller.myChallenges.isEmpty) {
                  return Center(
                    child: Text(
                      "No Challenges Found",
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 15.sp,
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      controller.fetchMyChallenges(),

                  child: ListView.separated(
                    padding: EdgeInsets.only(
                      left: 16.w,
                      right: 16.w,
                      top: 16.h,
                      bottom: 20.h,
                    ),

                    itemCount:
                    controller.myChallenges.length,

                    separatorBuilder: (_, __) =>
                        SizedBox(height: 14.h),

                    itemBuilder: (_, index) {

                      final item =
                      controller.myChallenges[index];

                      return _ChallengeCard(
                        item: item,
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {

    return Container(
      height: 58.h,

      padding: EdgeInsets.symmetric(
        horizontal: 16.w,
      ),

      child: Row(
        children: [
          InkWell(
            onTap: () {
              Navigator.pop(context);
            },

            child: SizedBox(
              width: 40.w,
              child: Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 22.sp,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                "Manage challenges",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          SizedBox(width: 40.w),
        ],
      ),
    );
  }
}
class _ChallengeCard extends StatelessWidget {

  final MyChallengeModel item;

  const _ChallengeCard({
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius:
      BorderRadius.circular(18.r),
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => ManageChallengeDetailScreen(
          challenge: item,
        ),));
      },
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: const Color(0xff171717),
          borderRadius:
          BorderRadius.circular(18.r),
        ),
        child: Row(
          children: [
            Container(
              width: 56.w,
              height: 56.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),

              child: ClipOval(
                child: Image.asset(
                  ChallengeIconHelper.icon(
                    item.reelType,
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            SizedBox(width: 16.w),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    _title(item),
                    maxLines: 1,
                    overflow:
                    TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight:
                      FontWeight.w600,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "Creation date: ${_formatDate(item.createdAt)}",
                    style: GoogleFonts.poppins(
                      color:
                      const Color(0xff9E9E9E),
                      fontSize: 14.sp,
                      fontWeight:
                      FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _title(MyChallengeModel item) {

    if (item.title != null &&
        item.title!.trim().isNotEmpty) {
      return item.title!;
    }

    if (item.question != null &&
        item.question!.trim().isNotEmpty) {
      return item.question!;
    }

    if (item.caption != null &&
        item.caption!.trim().isNotEmpty) {
      return item.caption!;
    }

    return "Untitled Challenge";
  }

  String _formatDate(String? date) {

    if (date == null) return "";

    try {

      final d = DateTime.parse(date);

      const months = [

        "Jan",
        "Feb",
        "Mar",
        "Apr",
        "May",
        "Jun",
        "Jul",
        "Aug",
        "Sep",
        "Oct",
        "Nov",
        "Dec"
      ];

      return "${d.day} ${months[d.month - 1]}, ${d.year}";

    } catch (_) {

      return "";
    }
  }
}