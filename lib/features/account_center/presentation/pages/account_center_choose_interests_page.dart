import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/navigation/app_routes.dart';
import '../../../../core/utils/app_session.dart';
import '../providers/account_center_provider.dart';

/// Final step of "Add another account" -> "Create a new account": lets the
/// freshly created account pick interests via `PUT /user/interests`
/// (skippable), then drops the user into the dashboard already switched
/// into the new account.
class AccountCenterChooseInterestsPage extends StatelessWidget {
  const AccountCenterChooseInterestsPage({super.key});

  static const _allowedInterests = [
    'Comedy',
    'Music',
    'Food',
    'Animals',
    'Sports',
    'Fitness & health',
    'Travel',
    'Beauty & Style',
    'Nature',
    'Gaming',
    'Family',
    'Motivation & advice',
  ];

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: di.sl<AccountCenterProvider>(),
      child: const _ChooseInterestsView(allowedInterests: _allowedInterests),
    );
  }
}

class _ChooseInterestsView extends StatefulWidget {
  const _ChooseInterestsView({required this.allowedInterests});

  final List<String> allowedInterests;

  @override
  State<_ChooseInterestsView> createState() => _ChooseInterestsViewState();
}

class _ChooseInterestsViewState extends State<_ChooseInterestsView> {
  final Set<String> _selected = {};

  void _finish() {
    AppSession.onLoginSuccess(context);
    context.go(AppRoutes.socialNavigation);
  }

  Future<void> _onSkip() async {
    final provider = context.read<AccountCenterProvider>();
    await provider.skipInterests();
    if (!mounted) return;
    _finish();
  }

  Future<void> _onContinue() async {
    final provider = context.read<AccountCenterProvider>();
    await provider.saveInterests(_selected.toList());
    if (!mounted) return;
    _finish();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AccountCenterProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 20.h),
            Padding(
              padding: EdgeInsets.only(top: 40.h),
              child: Column(
                children: [
                  Text(
                    'Choose your interests',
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
                    'Get better video recommendations',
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
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 12.w,
                    runSpacing: 12.h,
                    children: widget.allowedInterests.map((name) {
                      final isSelected = _selected.contains(name);
                      return GestureDetector(
                        onTap: () => setState(() {
                          if (isSelected) {
                            _selected.remove(name);
                          } else {
                            _selected.add(name);
                          }
                        }),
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
                          child: Text(
                            name,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 24.h),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18.r),
                      onTap: provider.isSubmitting ? null : _onSkip,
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
                          'Skip',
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
                      onTap: provider.isSubmitting ? null : _onContinue,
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
