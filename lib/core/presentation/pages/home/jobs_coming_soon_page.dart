import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/services_drawer.dart';

class JobsComingSoonPage extends StatelessWidget {
  const JobsComingSoonPage({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final title = localizations?.jobsComingSoonTitle ?? 'COMING SOON';

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const ServicesDrawer(),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false, locationName: 'New York'),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 32.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 352.w,
                      height: 352.w,
                      child: Image.asset(
                        'assets/images/jobs/jobs_coming_soon_calendar.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: -1,
        onTap: (index) {
          context.go('${AppRoutes.mainNavigation}?index=$index');
        },
      ),
    );
  }
}
