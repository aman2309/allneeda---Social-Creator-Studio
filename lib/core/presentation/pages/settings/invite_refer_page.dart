import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';

class InviteReferPage extends StatelessWidget {
  const InviteReferPage({super.key});

  static const String _referralCode = 'AMAN250';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);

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
                      Text(
                        l10n.inviteTitle,
                        style: AppTypography.h2.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: _InviteCard(
                      heroTitle: l10n.inviteHeroTitle,
                      heroSubtitle: l10n.inviteHeroSubtitle,
                      buttonLabel: l10n.inviteShareCta,
                      onInvite: () => _showShareSheet(context, messenger, l10n),
                    ),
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

  Future<void> _showShareSheet(
    BuildContext context,
    ScaffoldMessengerState messenger,
    AppLocalizations l10n,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      builder: (sheetContext) {
        final options = [
          _ShareOption(
            icon: Icons.chat,
            label: l10n.inviteDialogWhatsapp,
            color: const Color(0xFF25D366),
            onTap: () {
              Navigator.of(sheetContext).pop();
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.proBizComingSoon)),
              );
            },
          ),
          _ShareOption(
            icon: Icons.email,
            label: l10n.inviteDialogEmail,
            color: const Color(0xFFCF2027),
            onTap: () {
              Navigator.of(sheetContext).pop();
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.proBizComingSoon)),
              );
            },
          ),
          _ShareOption(
            icon: Icons.link,
            label: l10n.inviteDialogLink,
            color: const Color(0xFF5E35B1),
            onTap: () async {
              await Clipboard.setData(const ClipboardData(text: _referralCode));
              Navigator.of(sheetContext).pop();
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.inviteCopySuccess)),
              );
            },
          ),
          _ShareOption(
            icon: Icons.facebook,
            label: l10n.inviteDialogFacebook,
            color: const Color(0xFF1877F2),
            onTap: () {
              Navigator.of(sheetContext).pop();
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.proBizComingSoon)),
              );
            },
          ),
        ];

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                l10n.inviteDialogTitle,
                style: AppTypography.bodyLarge.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.lightBlack,
                ),
              ),
              SizedBox(height: 12.h),
              Divider(
                color: AppColors.lightBlack.withOpacity(0.12),
                height: 1.h,
              ),
              SizedBox(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: options
                    .map((option) => _ShareOptionButton(option: option))
                    .toList(),
              ),
              SizedBox(height: 24.h),
              _ReferralCodeRow(
                label: l10n.inviteReferralCodeLabel,
                code: _referralCode,
                copyLabel: l10n.inviteCopyCode,
                onCopy: () async {
                  await Clipboard.setData(
                    const ClipboardData(text: _referralCode),
                  );
                  messenger.showSnackBar(
                    SnackBar(content: Text(l10n.inviteCopySuccess)),
                  );
                },
              ),
            ],
          ),
        );
      },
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

class _ReferralCodeRow extends StatelessWidget {
  const _ReferralCodeRow({
    required this.label,
    required this.code,
    required this.copyLabel,
    required this.onCopy,
  });

  final String label;
  final String code;
  final String copyLabel;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE6E6E6)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightBlack,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  code,
                  style: AppTypography.bodyLarge.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    color: AppColors.brandRed,
                  ),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: onCopy,
            icon: Icon(Icons.copy, size: 18.w),
            label: Text(
              copyLabel,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.brandRed,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareOption {
  const _ShareOption({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
}

class _ShareOptionButton extends StatelessWidget {
  const _ShareOptionButton({required this.option});

  final _ShareOption option;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: option.onTap,
      child: Column(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: option.color.withOpacity(0.14),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(option.icon, size: 26.w, color: option.color),
          ),
          SizedBox(height: 8.h),
          Text(
            option.label,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.lightBlack,
            ),
          ),
        ],
      ),
    );
  }
}
