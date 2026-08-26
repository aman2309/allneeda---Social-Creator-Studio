import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/features/onboarding/presentation/providers/interest_selection_provider.dart';
import 'package:mr_amani_customer_app/features/onboarding/presentation/utils/interest_icons.dart';

class InterestSelectionPage extends StatelessWidget {
  const InterestSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => di.sl<InterestSelectionProvider>(),
      child: const _InterestSelectionView(),
    );
  }
}

class _InterestSelectionView extends StatefulWidget {
  const _InterestSelectionView();

  @override
  State<_InterestSelectionView> createState() => _InterestSelectionViewState();
}

class _InterestSelectionViewState extends State<_InterestSelectionView> {
  @override
  void initState() {
    super.initState();
    final provider = context.read<InterestSelectionProvider>();
    _checkIfAlreadyShown(provider);
    provider.loadInterests();
  }

  Future<void> _checkIfAlreadyShown(InterestSelectionProvider provider) async {
    final shown = await provider.checkIfAlreadyShown();
    if (shown && mounted) {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050505),

      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 20.h),

            /// TITLE
            Padding(
              padding: EdgeInsets.only(top: 40.h),
              child: Column(
                children: [
                  Text(
                    "Choose your interests",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 30.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.1,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    "Get better video recommendations",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: .55),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24.h),

            /// LIST
            Expanded(
              child: Consumer<InterestSelectionProvider>(
                builder: (context, provider, _) {
                  if (provider.loading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFFF2D78),
                      ),
                    );
                  }

                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 12.w,
                        runSpacing: 12.h,
                        children: provider.interests.map((item) {
                          final id = item.interestId;
                          final name = item.name;
                          final isSelected = provider.selectedIds.contains(id);

                          return GestureDetector(
                            onTap: () => provider.toggle(id),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: EdgeInsets.symmetric(
                                horizontal: 20.w,
                                vertical: 13.h,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFFF2D78)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(30.r),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFFFF2D78)
                                      : Colors.white.withValues(alpha: .12),
                                  width: 1.2,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    InterestIcons.iconFor(name),
                                    size: 15.sp,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    name,
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  );
                },
              ),
            ),

            /// ✅ BOTTOM BUTTONS (EXACT LIKE IMAGE)
            Container(
              padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 24.h),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18.r),
                      onTap: () async {
                        await context.read<InterestSelectionProvider>().skip();
                        if (!mounted) return;
                        await Permission.locationWhenInUse.request();
                        if (mounted) {
                          context.push(AppRoutes.login);
                        }
                      },
                      child: Container(
                        height: 52.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFF101010),
                          borderRadius: BorderRadius.circular(18.r),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: .08),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "Skip",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: 14.w),

                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18.r),
                      onTap: () async {
                        await context
                            .read<InterestSelectionProvider>()
                            .confirmSelection();

                        if (!mounted) return;
                        await Permission.locationWhenInUse.request();
                        if (mounted) {
                          context.push(AppRoutes.login);
                        }
                      },
                      child: Container(
                        height: 52.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18.r),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF3AA8FF),
                              Color(0xFF8A4DFF),
                              Color(0xFFFF2D78),
                            ],
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "Let's start",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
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
}
