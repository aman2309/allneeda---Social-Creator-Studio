import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/features/referral_program/models/referral_faq_model.dart';
import 'package:mr_amani_customer_app/features/referral_program/controller/referral_controller.dart';
import 'package:provider/provider.dart';

class ReferralFaqPage extends StatefulWidget {
  const ReferralFaqPage({super.key, required this.controller});

  final ReferralController controller;

  @override
  State<ReferralFaqPage> createState() => _ReferralFaqPageState();
}

class _ReferralFaqPageState extends State<ReferralFaqPage> {
  int? expandedIndex;

  @override
  void initState() {
    super.initState();

    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   if (!mounted) return;
    //
    //   widget.controller.loadReferralFaq();
    // });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      // Only load when FAQ data is not already available.
      if (widget.controller.referralFaq == null) {
        widget.controller.loadReferralFaq();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: widget.controller,
      child: Consumer<ReferralController>(
        builder: (context, controller, _) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: SafeArea(child: _buildBody(context, controller)),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, ReferralController controller) {
    if (controller.isFaqLoading && controller.referralFaq == null) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xffFF1D73),
          strokeWidth: 2,
        ),
      );
    }

    if (controller.faqErrorMessage != null && controller.referralFaq == null) {
      return _buildErrorState(context, controller);
    }

    final faqData = controller.referralFaq?.data;

    final items = faqData?.items ?? <ReferralFaqItem>[];

    return RefreshIndicator(
      color: const Color(0xffFF1D73),
      backgroundColor: const Color(0xff111111),
      onRefresh: controller.refreshReferralFaq,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          left: 20.w,
          right: 20.w,
          top: 10.h,
          bottom: 34.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),

            SizedBox(height: 24.h),

            ...List.generate(items.length, (index) {
              return Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: _buildFaqItem(item: items[index], index: index),
              );
            }),

            SizedBox(height: 22.h),

            _buildContactCard(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 42.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                context.pop();
              },
              child: SizedBox(
                width: 42.w,
                height: 42.w,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 25.w,
                  ),
                ),
              ),
            ),
          ),

          Text(
            'Referral FAQ',
            style: GoogleFonts.sora(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem({required ReferralFaqItem item, required int index}) {
    final bool isExpanded = expandedIndex == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() {
          expandedIndex = isExpanded ? null : index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xff101010),
          borderRadius: BorderRadius.circular(16.r),
          border: isExpanded
              ? Border.all(color: const Color(0xff2D2D2D), width: 1)
              : Border.all(color: const Color(0xff111111), width: 1),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      item.question,
                      style: GoogleFonts.sora(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                  ),

                  SizedBox(width: 12.w),

                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: Colors.white,
                    size: 25.w,
                  ),
                ],
              ),

              if (isExpanded) ...[
                SizedBox(height: 13.h),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    item.answer,
                    style: GoogleFonts.sora(
                      color: const Color(0xffD5D5D5),
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w400,
                      height: 1.38,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactCard(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 173.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xff10060B), Color(0xff35000F), Color(0xff5A001F)],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(left: 26.w, top: 28.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Still have questions ?',
                  style: GoogleFonts.sora(
                    color: Colors.white,
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),

                SizedBox(height: 8.h),

                Text(
                  'We are here to help.',
                  style: GoogleFonts.sora(
                    color: const Color(0xffAFAFAF),
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    height: 1.2,
                  ),
                ),

                SizedBox(height: 28.h),

                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    context.push(AppRoutes.referralContactSupport);
                  },

                  child: Container(
                    width: 202.w,
                    height: 52.h,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: const Color(0xffFF1D73),
                        width: 1.2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Contact support',
                      style: GoogleFonts.sora(
                        color: Colors.white,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            right: -2.w,
            bottom: 24.h,
            child: Image.asset(
              'assets/images/referral_help.png',
              width: 108.w,
              height: 102.w,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, ReferralController controller) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 30.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: Colors.white54,
              size: 42.w,
            ),

            SizedBox(height: 14.h),

            Text(
              'Unable to load FAQ.',
              textAlign: TextAlign.center,
              style: GoogleFonts.sora(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),

            SizedBox(height: 8.h),

            Text(
              controller.faqErrorMessage ?? '',
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.sora(color: Colors.white54, fontSize: 13.sp),
            ),

            SizedBox(height: 20.h),

            GestureDetector(
              onTap: () {
                controller.loadReferralFaq(refresh: true);
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 11.h),
                decoration: BoxDecoration(
                  color: const Color(0xffFF1D73),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  'Retry',
                  style: GoogleFonts.sora(
                    color: Colors.white,
                    fontSize: 15.sp,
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
