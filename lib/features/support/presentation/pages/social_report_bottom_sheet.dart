import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

import '../../../../core/widgets/loaders/themed_loader.dart';

class SocialReportBottomSheet extends StatefulWidget {
  const SocialReportBottomSheet({
    super.key,
    required this.reason,
    required this.isSubmittingNotifier,
    required this.errorNotifier,
    required this.onSubmit,
  });

  final String reason;
  final ValueNotifier<bool> isSubmittingNotifier;
  final ValueNotifier<String?> errorNotifier;
  final Future<void> Function(String reason, String description) onSubmit;

  @override
  State<SocialReportBottomSheet> createState() =>
      _SocialReportBottomSheetState();
}

class _SocialReportBottomSheetState extends State<SocialReportBottomSheet> {
  final TextEditingController _descriptionController = TextEditingController();

  static const Color _sheetColor = Colors.black;
  static const Color _fieldColor = AppColors.reportCardBg;
  static const Color _fieldBorderColor = AppColors.reportDivider;

  static const Color _secondaryTextColor = AppColors.textMuted;
  static const Color _dragHandleColor = Color(0xFF242424);
  static const Color _dividerColor = Color(0xFF232323);

  static const Color _errorBg = AppColors.reportErrorBg;
  static const Color _errorBorder = AppColors.reportErrorBorder;
  static const Color _errorText = AppColors.reportErrorText;

  bool _isSubmitting = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting || widget.isSubmittingNotifier.value) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSubmitting = true;
    });

    await widget.onSubmit(widget.reason, _descriptionController.text.trim());

    if (mounted) {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: Material(
        color: _sheetColor,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDragHandle(),
                _buildHeader(),
                _buildDivider(),
                _buildContent(),
                SizedBox(height: 24.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDragHandle() {
    return Center(
      child: Container(
        width: 40.w,
        height: 4.h,
        margin: EdgeInsets.only(top: 12.h, bottom: 20.h),
        decoration: BoxDecoration(
          color: _dragHandleColor,
          borderRadius: BorderRadius.circular(4.r),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Text(
        'Report',
        style: AppTypography.h2.copyWith(
          color: Colors.white,
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.only(top: 22.h),
      child: Container(
        height: 1.h,
        width: double.infinity,
        color: _dividerColor,
      ),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 24.h),

          // ----------------------------------------------------------
          // REASON LABEL
          // ----------------------------------------------------------
          Text(
            'Reason',
            style: AppTypography.bodyMedium.copyWith(
              color: _secondaryTextColor,
              fontSize: 14.sp,
              fontWeight: FontWeight.w300,
              height: 1.2,
            ),
          ),

          SizedBox(height: 6.h),

          // ----------------------------------------------------------
          // SELECTED REASON
          // ----------------------------------------------------------
          Text(
            widget.reason,
            style: AppTypography.h2.copyWith(
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),

          SizedBox(height: 24.h),

          // ----------------------------------------------------------
          // DESCRIPTION LABEL
          // ----------------------------------------------------------
          _buildDescriptionLabel(),

          SizedBox(height: 16.h),

          // ----------------------------------------------------------
          // DESCRIPTION FIELD
          // ----------------------------------------------------------
          _buildDescriptionField(),

          SizedBox(height: 28.h),

          // ----------------------------------------------------------
          // ERROR
          // ----------------------------------------------------------
          _buildErrorBanner(),

          // ----------------------------------------------------------
          // SUBMIT
          // ----------------------------------------------------------
          SizedBox(height: 20.h),

          _buildSubmitButton(),
        ],
      ),
    );
  }

  Widget _buildDescriptionLabel() {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'Say something about your report ',
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
          TextSpan(
            text: '(Optional)',
            style: AppTypography.bodyMedium.copyWith(
              color: _secondaryTextColor,
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionField() {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18.r),
      borderSide: const BorderSide(color: _fieldBorderColor, width: 1),
    );

    return TextField(
      controller: _descriptionController,
      minLines: 7,
      maxLines: 7,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      style: AppTypography.bodyMedium.copyWith(
        color: Colors.white,
        fontSize: 15.sp,
        fontWeight: FontWeight.w400,
        height: 1.25,
      ),
      cursorColor: Colors.white,
      decoration: InputDecoration(
        filled: true,
        fillColor: _fieldColor,

        contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),

        hintText: 'Tell us more about your report...',
        hintStyle: AppTypography.bodyMedium.copyWith(
          color: Colors.white10,
          fontSize: 15.sp,
          fontWeight: FontWeight.w400,
          height: 1.25,
        ),

        border: border,
        enabledBorder: border,
        focusedBorder: border,
        disabledBorder: border,
      ),
    );
  }

  Widget _buildErrorBanner() {
    return ValueListenableBuilder<String?>(
      valueListenable: widget.errorNotifier,
      builder: (context, error, _) {
        if (error == null || error.trim().isEmpty) {
          return const SizedBox.shrink();
        }

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: _errorBg,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: _errorBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline_rounded, color: _errorText, size: 20.w),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  error,
                  style: TextStyle(color: _errorText, fontSize: 13.sp),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  widget.errorNotifier.value = null;
                },
                child: Padding(
                  padding: EdgeInsets.all(2.w),
                  child: Icon(Icons.close, color: _errorText, size: 18.w),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSubmitButton() {
    return ValueListenableBuilder<bool>(
      valueListenable: widget.isSubmittingNotifier,
      builder: (context, isSubmitting, _) {
        final loading = isSubmitting || _isSubmitting;

        return SizedBox(
          width: double.infinity,
          height: 52.h,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppColors.buttonGradient,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: loading ? null : _handleSubmit,
                borderRadius: BorderRadius.circular(12.r),
                child: Center(
                  child: loading
                      ? SizedBox(
                          width: 22.w,
                          height: 22.w,
                          child: const ThemedLoader(
                            useLightColor: true,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Submit',
                          style: AppTypography.button.copyWith(
                            color: Colors.white,
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
