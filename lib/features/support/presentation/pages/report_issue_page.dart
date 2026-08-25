import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/buttons/custom_gradient_button.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/usecases/upload_file.dart';
import 'package:mr_amani_customer_app/features/support/presentation/pages/social_report_page.dart';
import 'package:mr_amani_customer_app/features/support/presentation/providers/support_provider.dart';
import 'package:mr_amani_customer_app/features/support/presentation/widgets/report_issue_widgets.dart';
import 'package:provider/provider.dart';

/// Full-page report form used for help/support and social reel reporting.
class ReportIssuePage extends StatefulWidget {
  const ReportIssuePage({super.key, this.realPostId});

  /// When set, submits via reel report API instead of help/support API.
  final int? realPostId;

  @override
  State<ReportIssuePage> createState() => _ReportIssuePageState();
}

class _ReportIssuePageState extends State<ReportIssuePage> {
  static const List<String> _reportReasons = [
    'Safety',
    'Spam',
    'Harassment',
    'Hate speech',
    'Violence',
    'False information',
    'Intellectual property',
    'Other',
  ];

  static const List<String> _reportTypes = [
    'General',
    'Content',
    'Nudity',
    'Copyright',
    'Other',
  ];

  late final TextEditingController _descriptionController;
  final ImagePicker _imagePicker = ImagePicker();
  final UploadFile _uploadFile = di.sl<UploadFile>();

  String? _selectedReason;
  String? _selectedReportType;
  File? _selectedImage;
  bool _hasShownSuccessDialog = false;

  bool get _isReelReport => widget.realPostId != null;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isReelReport) {
      return SocialReportPage(realPostId: widget.realPostId!);
    }

    return ChangeNotifierProvider(
      create: (_) => di.sl<SupportProvider>(),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Consumer<SupportProvider>(
            builder: (context, provider, _) {
              if (provider.reportIssueResponse != null &&
                  provider.reportIssueResponse!.success &&
                  !_hasShownSuccessDialog) {
                _hasShownSuccessDialog = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _showSubmissionDialog(
                    context,
                    l10n,
                    provider.reportIssueResponse!.message,
                  );
                });
              }

              if (provider.reportIssueResponse == null) {
                _hasShownSuccessDialog = false;
              }

              return _buildForm(
                context,
                l10n,
                isSubmitting: provider.isSubmittingIssue,
                onSubmit: () => _submitHelpReport(provider, l10n),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildForm(
    BuildContext context,
    AppLocalizations l10n, {
    required bool isSubmitting,
    required VoidCallback onSubmit,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ReportBackButton(onTap: () => context.pop()),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.reportIssueTitle,
                      style: AppTypography.h2.copyWith(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'Lorem Ipsum is simply dummy text',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textMuted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 18.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w),
          child: Container(height: 1.h, color: AppColors.reportDivider),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(18.w, 22.h, 18.w, 24.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ReportDropdown(
                  hint: 'Select a reason',
                  value: _selectedReason,
                  items: _reportReasons,
                  onChanged: (value) => setState(() => _selectedReason = value),
                ),
                SizedBox(height: 14.h),
                ReportDropdown(
                  hint: 'Report type',
                  value: _selectedReportType,
                  items: _reportTypes,
                  onChanged: (value) =>
                      setState(() => _selectedReportType = value),
                ),
                SizedBox(height: 14.h),
                _DescriptionField(
                  controller: _descriptionController,
                  label: l10n.reportIssueDescriptionLabel,
                ),
                SizedBox(height: 14.h),
                _ScreenshotUpload(
                  selectedImage: _selectedImage,
                  label: l10n.reportIssueAttachmentLabel,
                  onTap: () => _pickImage(context),
                  onRemove: () => setState(() => _selectedImage = null),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 20.h),
          child: CustomGradientButton(
            label: l10n.reportIssueSubmitButton,
            isLoading: isSubmitting,
            onPressed: isSubmitting ? null : onSubmit,
            height: 40,
            borderRadius: 10,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Future<void> _submitHelpReport(
    SupportProvider provider,
    AppLocalizations l10n,
  ) async {
    if (!_validateForm(l10n)) return;

    final screenshotUrl = await _uploadScreenshotIfNeeded();
    if (screenshotUrl == null && _selectedImage != null) {
      return;
    }

    await provider.submitReportIssue(
      branchId: 1,
      typeIssue: _selectedReason!,
      description: _descriptionController.text.trim(),
      screenShot: screenshotUrl ?? '',
      status: true,
    );

    if (provider.reportIssueError != null) {
      return;
    }

    if (provider.reportIssueResponse != null &&
        provider.reportIssueResponse!.success) {
      _descriptionController.clear();
      setState(() {
        _selectedReason = null;
        _selectedReportType = null;
        _selectedImage = null;
      });
    }
  }

  bool _validateForm(AppLocalizations l10n) {
    if (_selectedReason == null || _selectedReason!.isEmpty) {
      AppSnackbar.showError('Please select a reason');
      return false;
    }

    if (_selectedReportType == null || _selectedReportType!.isEmpty) {
      AppSnackbar.showError('Please select a report type');
      return false;
    }

    if (_descriptionController.text.trim().isEmpty) {
      AppSnackbar.showError(l10n.reportIssueDescriptionRequired);
      return false;
    }

    return true;
  }

  Future<String?> _uploadScreenshotIfNeeded() async {
    if (_selectedImage == null) return '';

    try {
      final uploadResult = await _uploadFile(_selectedImage!.path);
      return uploadResult.fold((failure) {
        AppSnackbar.showError('Failed to upload image: ${failure.message}');
        return null;
      }, (uploadedFile) => uploadedFile.url);
    } catch (e) {
      AppSnackbar.showError('Failed to upload image: $e');
      return null;
    }
  }

  Future<void> _showSubmissionDialog(
    BuildContext context,
    AppLocalizations l10n,
    String message,
  ) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => _SubmissionDialog(
        message: message.isNotEmpty ? message : l10n.reportIssueSuccessMessage,
      ),
    );
  }

  Future<void> _pickImage(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _UploadFromBottomSheet(),
    );

    if (source != null) {
      try {
        final XFile? image = await _imagePicker.pickImage(
          source: source,
          maxWidth: 1200,
          maxHeight: 1200,
          imageQuality: 85,
        );

        if (image != null && mounted) {
          setState(() {
            _selectedImage = File(image.path);
          });
        }
      } catch (e) {
        if (mounted) {
          AppSnackbar.showError('Failed to pick image: $e');
        }
      }
    }
  }
}

class _DescriptionField extends StatelessWidget {
  const _DescriptionField({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  static const Color _fieldColor = AppColors.reportFieldBg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: 130.h),
      decoration: BoxDecoration(
        color: _fieldColor,
        borderRadius: BorderRadius.circular(14.r),
      ),
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 14.h),
      alignment: Alignment.topLeft,
      child: TextField(
        controller: controller,
        maxLines: null,
        minLines: 5,
        keyboardType: TextInputType.multiline,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
          color: Colors.white,
          height: 1.4,
        ),
        decoration: InputDecoration(
          hintText: label,
          hintStyle: AppTypography.bodyMedium.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.textMuted,
            height: 1.4,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

class _ScreenshotUpload extends StatelessWidget {
  const _ScreenshotUpload({
    required this.selectedImage,
    required this.label,
    required this.onTap,
    required this.onRemove,
  });

  final File? selectedImage;
  final String label;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  static const Color _fieldColor = AppColors.reportFieldBg;

  String get _attachTitle {
    final optionalPattern = RegExp(r'\s*[\(\（].*[\)\）]\s*$');
    return label.replaceAll(optionalPattern, '').trim();
  }

  String? get _attachOptional {
    final match = RegExp(r'[\(\（]([^)\）]+)[\)\）]\s*$').firstMatch(label);
    if (match == null) return null;
    return '(${match.group(1)})';
  }

  @override
  Widget build(BuildContext context) {
    final optionalText = _attachOptional;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 118.h,
        decoration: BoxDecoration(
          color: _fieldColor,
          borderRadius: BorderRadius.circular(14.r),
          image: selectedImage != null
              ? DecorationImage(
                  image: FileImage(selectedImage!),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: selectedImage == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.image_outlined, size: 32.w, color: Colors.white),
                  SizedBox(height: 10.h),
                  Text(
                    _attachTitle,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMuted,
                      height: 1.3,
                    ),
                  ),
                  if (optionalText != null)
                    Text(
                      optionalText,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMuted,
                        height: 1.3,
                      ),
                    ),
                ],
              )
            : Stack(
                children: [
                  Positioned(
                    top: 8.h,
                    right: 8.w,
                    child: GestureDetector(
                      onTap: onRemove,
                      child: Container(
                        width: 26.w,
                        height: 26.w,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          size: 16.w,
                          color: Colors.white,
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

class _SubmissionDialog extends StatelessWidget {
  const _SubmissionDialog({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 84.w,
              height: 84.w,
              child: Image.asset('assets/images/dialogs/merchant_check.png'),
            ),
            SizedBox(height: 16.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UploadFromBottomSheet extends StatelessWidget {
  const _UploadFromBottomSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 191.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 26.h,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'Upload From',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Positioned(
            top: 24.h,
            right: 20.w,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Icon(Icons.close, size: 25.w),
            ),
          ),
          Positioned(
            top: 78.h,
            left: 0,
            right: 0,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(ImageSource.camera),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.camera_alt, size: 48.w),
                        SizedBox(height: 4.h),
                        const Text('Camera'),
                      ],
                    ),
                  ),
                  SizedBox(width: 86.w),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(ImageSource.gallery),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.photo_library, size: 48.w),
                        SizedBox(height: 4.h),
                        const Text('Files'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
