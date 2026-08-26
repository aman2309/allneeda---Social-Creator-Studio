import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/features/allneeda_studio/presentation/pages/allneeda_partner_programs_page.dart';
import '../widgets/studio_welcome_card.dart';
import '../widgets/studio_quick_access.dart';

class StudioContent extends StatelessWidget {
  final int selectedIndex;
  final VoidCallback onBackgroundTap;

  const StudioContent({
    super.key,
    required this.selectedIndex,
    required this.onBackgroundTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget content;

    switch (selectedIndex) {
      case 0:
        content = SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const StudioWelcomeCard(),
              SizedBox(height: 20.h),
              const StudioQuickAccess(),
            ],
          ),
        );
        break;

      case 3:
        content = const AllneedaPartnerProgramsPage();
        break;

      case 1:
      case 2:
      case 4:
      default:
        content = const _ComingSoonPage();
    }

    return GestureDetector(
      onTap: onBackgroundTap,
      behavior: HitTestBehavior.translucent,
      child: content,
    );
  }
}

class _ComingSoonPage extends StatelessWidget {
  const _ComingSoonPage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Coming soon',
        style: TextStyle(
          color: Colors.white,
          fontSize: 20.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
