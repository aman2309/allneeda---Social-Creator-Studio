import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../localization/app_localizations.dart';
import '../../themes/app_typography.dart';

Future<void> showMerchantAppDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) => const MerchantAppPromptDialog(),
  );
}

class MerchantAppPromptDialog extends StatelessWidget {
  const MerchantAppPromptDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 28.w),
      child: Container(
        padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 28.h),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1AC459), Color(0xFF1AB64F)],
          ),
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 18.r,
              offset: Offset(0, 12.h),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: _CloseButton(onTap: () => Navigator.of(context).pop()),
            ),
            SizedBox(height: 8.h),
            _Badge(),
            Text(
              localizations.merchantAppDialogMessage,
              style: AppTypography.h5.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1.4,
                shadows: [
                  Shadow(
                    color: Colors.black.withOpacity(0.2),
                    offset: Offset(0, 4.h),
                    blurRadius: 4.r,
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 28.h),
            Row(
              children: [
                Expanded(
                  child: _StoreButton(
                    assetPath: 'assets/icons/dialogs/app_store.png',
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _StoreButton(
                    assetPath: 'assets/icons/dialogs/google_play.png',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150.w,
      width: 150.w,
      child: DecoratedBox(
        decoration: BoxDecoration(boxShadow: [

          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30.r),
          child: Image.asset(
            'assets/images/dialogs/merchant_check.png',
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

class _StoreButton extends StatelessWidget {
  const _StoreButton({required this.assetPath});

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.of(context).pop();
        },
        borderRadius: BorderRadius.circular(25.r),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 12.r,
                offset: Offset(0, 6.h),
              ),
            ],
          ),
          child: Center(
            child: Image.asset(assetPath, height: 28.h, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(0.18),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          height: 36.w,
          width: 36.w,
          child: Icon(Icons.close, color: Colors.white, size: 20.w),
        ),
      ),
    );
  }
}
