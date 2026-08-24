import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../controllers/allneeda_studio_controller.dart';
import '../widgets/studio_header.dart';
import '../widgets/studio_profile_popup.dart';
import '../widgets/studio_welcome_card.dart';
import '../widgets/studio_quick_access.dart';
import '../widgets/studio_bottom_nav.dart';
import 'allneeda_partner_programs_page.dart';

class AllneedaStudioPage extends StatelessWidget {
  const AllneedaStudioPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AllneedaStudioController(),
      child: const _AllneedaStudioView(),
    );
  }
}

class _AllneedaStudioView extends StatelessWidget {
  const _AllneedaStudioView();

  @override
  Widget build(BuildContext context) {
    return Consumer<AllneedaStudioController>(
      builder: (context, controller, _) {
        final isEarn = controller.selectedIndex == 3;

        return Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    SizedBox(height: 14.h),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: StudioHeader(
                        title: isEarn
                            ? 'Allneeda Partner Programs'
                            : 'Allneeda studio',
                      ),
                    ),

                    SizedBox(height: isEarn ? 8.h : 24.h),

                    Expanded(
                      child: _StudioContent(
                        selectedIndex: controller.selectedIndex,
                        onBackgroundTap: controller.closeProfilePopup,
                      ),
                    ),

                    StudioBottomNav(
                      selectedIndex: controller.selectedIndex,
                      onChanged: controller.changeTab,
                    ),
                  ],
                ),

                if (controller.showProfilePopup)
                  Positioned(
                    top: 68.h,
                    right: 20.w,
                    child: const StudioProfilePopup(),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StudioContent extends StatelessWidget {
  final int selectedIndex;
  final VoidCallback onBackgroundTap;

  const _StudioContent({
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
