import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Transfer / move chats info page (Figma: Transfer chats to Android + exporting state)
class SocialTransferChatsPage extends StatefulWidget {
  const SocialTransferChatsPage({
    super.key,
    this.title = 'Move chats to Android',
  });

  /// Page title (can be overridden to reuse for Android if needed)
  final String title;

  @override
  State<SocialTransferChatsPage> createState() =>
      _SocialTransferChatsPageState();
}

class _SocialTransferChatsPageState extends State<SocialTransferChatsPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progressController;

  bool _isExporting = false;
  bool _hasCompleted = false;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _progressController.addStatusListener(_handleAnimationStatus);
  }

  @override
  void dispose() {
    _progressController.removeStatusListener(_handleAnimationStatus);
    _progressController.dispose();
    super.dispose();
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_hasCompleted) {
      _hasCompleted = true;
      _showSuccessDialog();
    }
  }

  void _handleStart() {
    if (_isExporting) {
      return;
    }
    setState(() {
      _isExporting = true;
    });
    _hasCompleted = false;
    _progressController
      ..reset()
      ..forward();
  }

  Future<void> _showSuccessDialog() async {
    if (!mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (dialogContext) {
        return Center(
          child: _TransferSuccessDialog(
            onBack: () {
              Navigator.of(dialogContext).pop();
              context.pop();
            },
          ),
        );
      },
    );

    await Future<void>.delayed(const Duration(seconds: 4));

    if (!mounted) return;
    if (Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
      if (mounted) {
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _Header(title: widget.title),
            SizedBox(height: 24.h),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 36.h),
                    _Illustration(),
                    SizedBox(height: 40.h),
                    Text(
                      _isExporting ? 'Exporting chat history' : widget.title,
                      textAlign: TextAlign.center,
                      style: AppTypography.h3.copyWith(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      _isExporting
                          ? 'Keep your phone unlocked and this app open'
                          : 'Transfer your chat history and media to your \n new android phone.',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                        height: 1.5,
                      ),
                    ),
                    if (!_isExporting) ...[
                      SizedBox(height: 16.h),
                      Text(
                        'You will not be able to transfer later if you skip \n this step',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 24.h),
              child: _isExporting
                  ? AnimatedBuilder(
                      animation: _progressController,
                      builder: (context, _) {
                        final progress = (_progressController.value * 100)
                            .clamp(0, 100)
                            .toDouble();
                        return _ExportingSection(
                          progress: progress,
                          onCancel: () {
                            _progressController.stop();
                            context.pop();
                          },
                        );
                      },
                    )
                  : _StartButton(label: 'Start', onPressed: _handleStart),
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 24.h, 18.w, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTypography.h3.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(width: 40.w),
        ],
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240.w,
      height: 220.h,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.r),
        child: Container(
          color: const Color(0xFF111111),
          alignment: Alignment.center,
          child: Image.asset(
            'assets/images/social/social_transfer_chats_illustration.png',
            width: 240.w,
            height: 220.h,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

class _ExportingSection extends StatelessWidget {
  const _ExportingSection({required this.progress, required this.onCancel});

  /// Progress value from 0 to 100.
  final double progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Exporting',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(height: 8.h),
        _ExportProgressBar(progress: progress),
        SizedBox(height: 24.h),
        _CancelButton(onPressed: onCancel),
      ],
    );
  }
}

class _ExportProgressBar extends StatelessWidget {
  const _ExportProgressBar({required this.progress});

  /// Progress value from 0 to 100.
  final double progress;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final clampedProgress = progress.clamp(0, 100) / 100;
        final barWidth = maxWidth * clampedProgress;

        return Container(
          height: 8.h,
          width: maxWidth,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100.r),
            border: Border.all(width: 1.w, color: const Color(0xFFFF467E)),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: barWidth,
              height: 8.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100.r),
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CancelButton extends StatelessWidget {
  const _CancelButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 60.h,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(width: 1.w, color: const Color(0xFFFF467E)),
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),
          onPressed: onPressed,
          child: Text(
            'Cancel',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFFFF467E),
            ),
          ),
        ),
      ),
    );
  }
}

class _TransferSuccessDialog extends StatelessWidget {
  const _TransferSuccessDialog({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 335.w,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 4.h),
            Container(
              width: 120.w,
              height: 120.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFE5F9ED),
              ),
              alignment: Alignment.center,
              child: Container(
                width: 80.w,
                height: 80.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF37C772),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.check, color: Colors.white, size: 36.w),
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              'All chats has been transferred successfully.',
              textAlign: TextAlign.center,
              style: AppTypography.h3.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF303030),
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              'Lorem Ipsum is simply dummy text of the printing and typesetting industry.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 13.sp,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF898989),
                height: 1.5,
              ),
            ),
            SizedBox(height: 24.h),
            SizedBox(
              width: double.infinity,
              height: 56.h,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  onPressed: onBack,
                  child: Text(
                    'Back',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StartButton extends StatelessWidget {
  const _StartButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 60.h,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.r),
          gradient: const LinearGradient(
            colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),
          onPressed: onPressed,
          child: Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
