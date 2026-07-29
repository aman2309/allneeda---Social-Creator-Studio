import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Chat lock info page matching the latest Figma design
class SocialChatLockPage extends StatelessWidget {
  const SocialChatLockPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _HeaderSection(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 40.h),
                    Center(
                      child: Image.asset(
                        'assets/icons/social/security_notifications_shield.png',
                        width: 70.w,
                        height: 70.w,
                        fit: BoxFit.contain,
                      ),
                    ),
                    SizedBox(height: 32.h),
                    _DescriptionWithLearnMore(),
                    SizedBox(height: 32.h),
                    _UnlockButton(context: context),
                    SizedBox(height: 12.h),
                    _BottomDescriptionText(),
                    SizedBox(height: 40.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection();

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
                color: const Color(0xFF111111),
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
            'Chat lock',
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

class _DescriptionWithLearnMore extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          children: [
            TextSpan(
              text:
                  'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. ',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white.withOpacity(0.5),
                height: 1.4,
              ),
            ),
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: _GradientText(
                'Learn more',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w900,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnlockButton extends StatelessWidget {
  const _UnlockButton({required this.context});

  final BuildContext context;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        _UnlockConfirmationDialog.show(context);
      },
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        height: 48.h,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF353536),
          borderRadius: BorderRadius.circular(16.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 12.5.w),
        child: Align(
          alignment: Alignment.centerLeft,
          child: _GradientText(
            'Unlock and clear locked chats',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
              height: 1.4,
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomDescriptionText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text(
      'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s',
      style: AppTypography.bodySmall.copyWith(
        fontSize: 10.sp,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF969696),
        height: 1.4,
      ),
    );
  }
}

class _GradientText extends StatelessWidget {
  const _GradientText(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) {
        return const LinearGradient(
          colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
        ).createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height));
      },
      blendMode: BlendMode.srcIn,
      child: Text(text, style: style),
    );
  }
}

/// Unlock confirmation dialog matching Figma design
class _UnlockConfirmationDialog extends StatelessWidget {
  const _UnlockConfirmationDialog();

  static void show(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (dialogContext) => const _UnlockConfirmationDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 303.5.w,
        decoration: BoxDecoration(
          color: const Color(0xFF353536),
          borderRadius: BorderRadius.circular(16.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DialogTitle(),
            SizedBox(height: 5.h),
            _DialogDescription1(),
            SizedBox(height: 12.h),
            _DialogDescription2(),
            SizedBox(height: 12.h),
            _DividerLine(),
            SizedBox(height: 16.h),
            _UnlockAndClearButton(context: context),
            SizedBox(height: 16.h),
            _DividerLine(),
            SizedBox(height: 16.h),
            _CancelButton(context: context),
          ],
        ),
      ),
    );
  }
}

class _DialogTitle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text(
      'Locked chats will be cleared and unlocked',
      textAlign: TextAlign.center,
      style: AppTypography.bodyMedium.copyWith(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: Colors.white,
        letterSpacing: 0.2,
        height: 1.4,
      ),
    );
  }
}

class _DialogDescription1 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text(
      'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book',
      textAlign: TextAlign.center,
      style: AppTypography.bodySmall.copyWith(
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        color: Colors.white.withOpacity(0.5),
        height: 1.4,
      ),
    );
  }
}

class _DialogDescription2 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text(
      'Lorem Ipsum is simply dummy text of the printing and typesetting industry. ',
      textAlign: TextAlign.center,
      style: AppTypography.bodySmall.copyWith(
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        color: Colors.white.withOpacity(0.5),
        height: 1.4,
      ),
    );
  }
}

class _DividerLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1.h,
      width: double.infinity,
      color: Colors.white.withOpacity(0.1),
    );
  }
}

class _UnlockAndClearButton extends StatelessWidget {
  const _UnlockAndClearButton({required this.context});

  final BuildContext context;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
        // TODO: Handle unlock and clear action
      },
      child: _GradientText(
        'Unlock and clear',
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 16.sp,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
          height: 1.4,
        ),
      ),
    );
  }
}

class _CancelButton extends StatelessWidget {
  const _CancelButton({required this.context});

  final BuildContext context;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
      },
      child: Text(
        'Cancel',
        textAlign: TextAlign.center,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 16.sp,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
          color: AppColors.brandRed,
          height: 1.4,
        ),
      ),
    );
  }
}
