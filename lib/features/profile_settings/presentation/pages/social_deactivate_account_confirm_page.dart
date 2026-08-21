import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/services/logout_service.dart';
import 'social_deactivate_account_processing_page.dart';
import 'social_deactivate_account_reason_page.dart';

/// Confirmation page for deactivating user account
class SocialDeactivateAccountConfirmPage extends StatelessWidget {
  const SocialDeactivateAccountConfirmPage({
    super.key,
    required this.phoneNumber,
    this.deactivateExtra,
  });

  final String phoneNumber;
  final DeactivateConfirmExtra? deactivateExtra;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _HeaderSection(),
            SizedBox(height: 32.h),
            Stack(
              alignment: Alignment.center,
              children: [_WarningIcon(), _ShieldIcon()],
            ),
            SizedBox(height: 16.h),
            _PhoneNumberText(phoneNumber: phoneNumber),
            SizedBox(height: 8.h),
            _ProceedText(),
            SizedBox(height: 16.h),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: _DescriptionText(),
              ),
            ),
            _DeactivateButton(deactivateExtra: deactivateExtra),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 24.h, 18.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20.w,
              ),
            ),
          ),
          SizedBox(width: 20.w),
          Text(
            'Deactivate my account',
            textAlign: TextAlign.center,
            style: AppTypography.h3.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShieldIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        'assets/icons/social/deactivate_shield.webp',
        width: 70.w,
        height: 70.w,
        fit: BoxFit.contain,
      ),
    );
  }
}

class _WarningIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: SvgPicture.asset(
        'assets/icons/social/deactivate_warning_ellipse.svg',
        width: 114.w,
        height: 114.w,
        fit: BoxFit.contain,
        placeholderBuilder: (context) {
          // Fallback to programmatic warning icon if asset not found
          return Container(
            width: 114.w,
            height: 114.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFFF467E), width: 3.w),
              color: const Color(0xFFFFE5EC),
            ),
            child: Icon(
              Icons.warning_rounded,
              size: 60.w,
              color: const Color(0xFFFF467E),
            ),
          );
        },
      ),
    );
  }
}

class _PhoneNumberText extends StatelessWidget {
  const _PhoneNumberText({required this.phoneNumber});

  final String phoneNumber;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        phoneNumber,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _ProceedText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Proceed to delete this account',
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _DescriptionText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text(
      "Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book.",
      textAlign: TextAlign.center,
      style: AppTypography.bodyMedium.copyWith(
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        color: Colors.white.withValues(alpha: 0.8),
        height: 1.4,
      ),
    );
  }
}

class _DeactivateButton extends StatefulWidget {
  const _DeactivateButton({this.deactivateExtra});

  final DeactivateConfirmExtra? deactivateExtra;

  @override
  State<_DeactivateButton> createState() => _DeactivateButtonState();
}

class _DeactivateButtonState extends State<_DeactivateButton> {
  bool _isLoading = false;

  Future<void> _onDeactivatePressed(BuildContext context) async {
    if (_isLoading) return;

    final extra = widget.deactivateExtra;
    if (extra == null) {
      AppSnackbar.showError('Missing deactivation data');
      return;
    }

    setState(() => _isLoading = true);

    if (context.mounted) {
      showSocialDeactivateAccountProcessingDialog(context);
    }

    try {
      final authDataSource = sl<AuthRemoteDataSource>();
      await authDataSource.deactivateVerify(
        howCanWeImprove: extra.howCanWeImprove,
        timeFrame: extra.timeFrame,
        reason: extra.reason,
      );

      await LogoutService.clearAllOnLogout();

      if (context.mounted) {
        Navigator.of(context).pop();
        context.go('/login');
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop();
        AppSnackbar.showError(e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Container(
        width: double.infinity,
        height: 51.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _isLoading ? null : () => _onDeactivatePressed(context),
            borderRadius: BorderRadius.circular(10.r),
            child: Center(
              child: _isLoading
                  ? SizedBox(
                      width: 24.w,
                      height: 24.w,
                      child: const ThemedLoader(
                        useLightColor: true,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      'Deactivate account',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
