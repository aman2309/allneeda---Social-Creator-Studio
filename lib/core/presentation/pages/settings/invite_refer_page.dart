import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/error/error_widget.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:provider/provider.dart';

import '../../../../features/referral/presentation/providers/referral_provider.dart';

class InviteReferPage extends StatefulWidget {
  const InviteReferPage({super.key});

  @override
  State<InviteReferPage> createState() => _InviteReferPageState();
}

class _InviteReferPageState extends State<InviteReferPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ReferralProvider>().loadScreen();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFA31016), Color(0xFF3D0608)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              children: [
                const ServicesAppBar(useSliver: false),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 24.h,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: _BackButton(),
                      ),
                      Consumer<ReferralProvider>(
                        builder: (context, provider, _) {
                          return Text(
                            provider.screenData?.screen.title ??
                                l10n.inviteTitle,
                            style: AppTypography.h2.copyWith(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Consumer<ReferralProvider>(
                    builder: (context, provider, _) {
                      if (provider.isLoadingScreen &&
                          provider.screenData == null) {
                        return const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        );
                      }
                      if (provider.error != null &&
                          provider.screenData == null) {
                        return AppErrorWidget(
                          failure: provider.error!,
                          onRetry: () =>
                              provider.loadScreen(forceRefresh: true),
                        );
                      }
                      final card = provider.screenData?.screen.card;
                      return Align(
                        alignment: Alignment.topCenter,
                        child: _InviteCard(
                          heroTitle: card?.title ?? l10n.inviteHeroTitle,
                          heroSubtitle:
                              card?.description ?? l10n.inviteHeroSubtitle,
                          buttonLabel: card?.buttonText ?? l10n.inviteShareCta,
                          onInvite: () => context.push(AppRoutes.inviteSendTo),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 28.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Icon(Icons.arrow_back, size: 22.w, color: Colors.white),
    );
  }
}

class _InviteCard extends StatelessWidget {
  const _InviteCard({
    required this.heroTitle,
    required this.heroSubtitle,
    required this.buttonLabel,
    required this.onInvite,
  });

  final String heroTitle;
  final String heroSubtitle;
  final String buttonLabel;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14.r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Container(
          width: 328.w,
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
          decoration: BoxDecoration(
            color: const Color(0x1AC2B58E),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: const Color(0xFFBB0000), width: 1.w),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 228.h,
                child: SvgPicture.asset(
                  'assets/images/illustrations/invite_reward.svg',
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: 18.h),
              Text(
                heroTitle,
                textAlign: TextAlign.center,
                style: AppTypography.h3.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 22.h / 18.sp,
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                heroSubtitle,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFFE2FF9E),
                  height: 22.h / 16.sp,
                ),
              ),
              SizedBox(height: 22.h),
              SizedBox(
                width: 222.w,
                height: 50.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF6E168),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    side: BorderSide(
                      color: const Color(0xFF8F8484),
                      width: 1.w,
                    ),
                    elevation: 0,
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: onInvite,
                  child: Text(
                    buttonLabel,
                    style: AppTypography.button.copyWith(
                      fontSize: 19.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
