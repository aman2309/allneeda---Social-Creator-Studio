import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';

/// Refund claim page matching the Shopping app Figma design.
class OrderRefundPage extends StatefulWidget {
  const OrderRefundPage({super.key});

  @override
  State<OrderRefundPage> createState() => _OrderRefundPageState();
}

class _OrderRefundPageState extends State<OrderRefundPage> {
  final TextEditingController _issueController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _issueController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = l10n?.translate('refundTitle') ?? 'Refund';
    final typeLabel = l10n?.translate('refundTypeLabel') ?? 'Type of issue';
    final typePlaceholder =
        l10n?.translate('refundTypePlaceholder') ?? 'Your issue here';
    final commentLabel =
        l10n?.translate('refundCommentLabel') ?? 'Add your comment';
    final commentPlaceholder =
        l10n?.translate('refundCommentPlaceholder') ?? 'Description here';
    final screenshotLabel =
        l10n?.translate('refundScreenshotLabel') ??
        'Attach screenshot (optional)';
    final uploadLabel = l10n?.translate('refundUpload') ?? 'Upload';
    final submitLabel = l10n?.translate('refundSubmit') ?? 'Submit Claim';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ServicesAppBar(useSliver: false),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                child: Column(
                  children: [
                    SizedBox(height: 24.h),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => context.pop(),
                        ),
                        Expanded(
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            style: AppTypography.h3.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                          ),
                        ),
                        SizedBox(width: 48.w), // balance for trailing space
                      ],
                    ),
                    SizedBox(height: 24.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F3F3),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            typeLabel,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          _FormFieldContainer(
                            child: AppTextField(
                              controller: _issueController,
                              hintText: typePlaceholder,
                              fillColor: Colors.white.withOpacity(0.8),
                              borderColor: Colors.transparent,
                              focusedBorderColor: Colors.transparent,
                            ),
                          ),
                          SizedBox(height: 18.h),
                          Text(
                            commentLabel,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          _FormFieldContainer(
                            child: AppTextField(
                              controller: _commentController,
                              hintText: commentPlaceholder,
                              maxLines: 4,
                              fillColor: Colors.white.withOpacity(0.8),
                              borderColor: Colors.transparent,
                              focusedBorderColor: Colors.transparent,
                            ),
                          ),
                          SizedBox(height: 18.h),
                          Text(
                            screenshotLabel,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          _FormFieldContainer(
                            child: Row(
                              children: [
                                Expanded(
                                  child: AppTextField(
                                    readOnly: true,
                                    hintText: '',
                                    fillColor: Colors.white.withOpacity(0.8),
                                    borderColor: Colors.transparent,
                                    focusedBorderColor: Colors.transparent,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                _UploadButton(label: uploadLabel),
                              ],
                            ),
                          ),
                          SizedBox(height: 32.h),
                          SizedBox(
                            width: double.infinity,
                            height: 48.h,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.brandRed,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                elevation: 3,
                              ),
                              onPressed: () => _showSubmitDialog(context),
                              child: Text(
                                submitLabel,
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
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
            ],
          ),
        ),
      ),
    );
  }
}

class _FormFieldContainer extends StatelessWidget {
  const _FormFieldContainer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: const Color(0xFFBDBDBD).withOpacity(0.6),
          width: 1.w,
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      child: child,
    );
  }
}

class _UploadButton extends StatelessWidget {
  const _UploadButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36.h,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandRed,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          elevation: 2,
        ),
        onPressed: () => _showUploadSheet(context),
        icon: const Icon(Icons.upload_rounded, size: 18),
        label: Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

void _showUploadSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final title = l10n?.translate('refundUploadTitle') ?? 'Upload From';
  final cameraLabel = l10n?.translate('refundUploadCamera') ?? 'Camera';
  final filesLabel = l10n?.translate('refundUploadFiles') ?? 'Files';

  showModalBottomSheet<void>(
    context: context,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (sheetContext) {
      return Container(
        padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 28.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
          color: Colors.white,
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Spacer(),
                Expanded(
                  flex: 4,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF030213),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            ),
            SizedBox(height: 24.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _UploadOption(
                  icon: Icons.camera_alt_rounded,
                  label: cameraLabel,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    // TODO: camera picker integration
                  },
                ),
                _UploadOption(
                  icon: Icons.insert_drive_file_rounded,
                  label: filesLabel,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    // TODO: file picker integration
                  },
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

class _UploadOption extends StatelessWidget {
  const _UploadOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 64.w,
            height: 64.w,
            decoration: BoxDecoration(
              color: const Color(0xFF030213),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Icon(icon, color: Colors.white, size: 28.w),
          ),
          SizedBox(height: 8.h),
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              color: const Color(0xFF030213),
              decoration: TextDecoration.underline,
            ),
          ),
        ],
      ),
    );
  }
}

void _showSubmitDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final message =
      l10n?.translate('refundSuccessMessage') ??
      'Your chargeback request has been submitted successfully.';

  showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Container(
          width: 300.w,
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle,
                color: AppColors.promotionGreen,
                size: 64.w,
              ),
              SizedBox(height: 16.h),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.lightBlack,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
