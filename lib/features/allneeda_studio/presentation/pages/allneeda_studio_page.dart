import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/features/allneeda_studio/presentation/widgets/studio_content.dart';
import 'package:provider/provider.dart';
import '../controllers/allneeda_studio_controller.dart';
import '../widgets/studio_header.dart';
import '../widgets/studio_profile_popup.dart';
import '../widgets/studio_bottom_nav.dart';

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
                      child: StudioContent(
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
