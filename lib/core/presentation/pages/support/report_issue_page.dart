import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/usecases/upload_file.dart';
import 'package:mr_amani_customer_app/features/privacy_policy/presentation/providers/help_provider.dart';
import 'package:provider/provider.dart';

class ReportIssuePage extends StatefulWidget {
  const ReportIssuePage({super.key});

  @override
  State<ReportIssuePage> createState() => _ReportIssuePageState();
}

class _ReportIssuePageState extends State<ReportIssuePage> {
  late final TextEditingController _typeController;
  late final TextEditingController _descriptionController;
  final ImagePicker _imagePicker = ImagePicker();
  final UploadFile _uploadFile = di.sl<UploadFile>();
  File? _selectedImage;
  bool _hasShownSuccessDialog = false;

  @override
  void initState() {
    super.initState();
    _typeController = TextEditingController();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _typeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ChangeNotifierProvider(
      create: (_) => di.sl<HelpProvider>(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Consumer<HelpProvider>(
            builder: (context, provider, _) {
              // Show success dialog when submission is successful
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

              // Reset flag when response is cleared (new submission started)
              if (provider.reportIssueResponse == null) {
                _hasShownSuccessDialog = false;
              }

              return Column(
                children: [
                  const ServicesAppBar(
                    useSliver: false,
                    activeAction: ServicesAppBarAction.help,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 12.h,
                    ),
                    child: Row(
                      children: [
                        const _BackButton(),
                        SizedBox(width: 12.w),
                        Text(
                          l10n.reportIssueTitle,
                          style: AppTypography.h2.copyWith(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.lightBlack,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: SingleChildScrollView(
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F0F0),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 24.h,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _FieldSection(
                                label: l10n.reportIssueTypeLabel,
                                child: _InputContainer(
                                  child: AppTextField(
                                    controller: _typeController,
                                    hintText: l10n.reportIssueTypeValue,
                                    fillColor: Colors.transparent,
                                    showBorder: false,
                                  ),
                                ),
                              ),
                              SizedBox(height: 18.h),
                              _FieldSection(
                                label: l10n.reportIssueDescriptionLabel,
                                child: _InputContainer(
                                  height: 96.h,
                                  child: AppTextField(
                                    controller: _descriptionController,
                                    hintText: l10n.reportIssueDescriptionValue,
                                    maxLines: 4,
                                    height:
                                        88.h, // 96.h - 8.h (vertical padding)
                                    fillColor: Colors.transparent,
                                    showBorder: false,
                                  ),
                                ),
                              ),
                              SizedBox(height: 18.h),
                              _FieldSection(
                                label: l10n.reportIssueAttachmentLabel,
                                child: _AttachmentPreview(
                                  selectedImage: _selectedImage,
                                  onUpload: () => _pickImage(context),
                                  onRemove: () {
                                    setState(() {
                                      _selectedImage = null;
                                    });
                                  },
                                ),
                              ),
                              SizedBox(height: 32.h),
                              SizedBox(
                                width: double.infinity,
                                height: 48.h,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    elevation: 4,
                                    backgroundColor: AppColors.brandRed,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                    shadowColor: Colors.black.withOpacity(0.25),
                                  ),
                                  onPressed: provider.isSubmittingIssue
                                      ? null
                                      : () => _submitReport(provider, l10n),
                                  child: provider.isSubmittingIssue
                                      ? SizedBox(
                                          width: 20.w,
                                          height: 20.w,
                                          child: ThemedLoader(
                                            useLightColor: true,
                                            strokeWidth: 2.w,
                                          ),
                                        )
                                      : Text(
                                          l10n.reportIssueSubmitButton,
                                          style: AppTypography.button.copyWith(
                                            fontSize: 16.sp,
                                            letterSpacing: 0,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _submitReport(
    HelpProvider provider,
    AppLocalizations l10n,
  ) async {
    // Validate form
    if (_typeController.text.trim().isEmpty) {
      AppSnackbar.showError(l10n.reportIssueTypeRequired);
      return;
    }

    if (_descriptionController.text.trim().isEmpty) {
      AppSnackbar.showError(l10n.reportIssueDescriptionRequired);
      return;
    }

    // Upload image first if one is selected
    String screenshotUrl = '';
    if (_selectedImage != null) {
      try {
        final uploadResult = await _uploadFile(_selectedImage!.path);
        final uploadedFile = uploadResult.fold((failure) {
          AppSnackbar.showError('Failed to upload image: ${failure.message}');
          return null;
        }, (uploadedFile) => uploadedFile);

        if (uploadedFile == null) {
          return; // Stop submission if upload failed
        }

        screenshotUrl = uploadedFile.url;
      } catch (e) {
        AppSnackbar.showError('Failed to upload image: $e');
        return;
      }
    }

    // Submit report (using default branchId of 1, can be updated later to get from user context)
    await provider.submitReportIssue(
      branchId: 1, // TODO: Get from user context or settings
      typeIssue: _typeController.text.trim(),
      description: _descriptionController.text.trim(),
      screenShot: screenshotUrl,
      status: true,
    );

    // Handle error if any
    if (provider.reportIssueError != null) {
      // Error is already shown via snackbar by error interceptor
      return;
    }

    // Clear form on success
    if (provider.reportIssueResponse != null &&
        provider.reportIssueResponse!.success) {
      _typeController.clear();
      _descriptionController.clear();
      setState(() {
        _selectedImage = null;
      });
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

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        width: 36.w,
        height: 36.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Icon(Icons.arrow_back, size: 18.w, color: Colors.black),
      ),
    );
  }
}

class _FieldSection extends StatelessWidget {
  const _FieldSection({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        SizedBox(height: 8.h),
        child,
      ],
    );
  }
}

class _InputContainer extends StatelessWidget {
  const _InputContainer({required this.child, this.height});

  final Widget child;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: const Color(0xFF878787).withOpacity(0.45),
          width: 1.w,
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      alignment: height != null ? Alignment.topLeft : Alignment.centerLeft,
      child: child,
    );
  }
}

class _AttachmentPreview extends StatelessWidget {
  const _AttachmentPreview({
    required this.onUpload,
    this.selectedImage,
    this.onRemove,
  });

  final VoidCallback onUpload;
  final File? selectedImage;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: const Color(0xFF878787).withOpacity(0.45),
          width: 1.w,
        ),
        image: selectedImage != null
            ? DecorationImage(
                image: FileImage(selectedImage!),
                fit: BoxFit.cover,
              )
            : null,
        color: selectedImage == null ? const Color(0xFFF0F0F0) : null,
      ),
      child: Stack(
        children: [
          if (selectedImage == null)
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.only(right: 12.w),
                child: GestureDetector(
                  onTap: onUpload,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brandRed,
                      borderRadius: BorderRadius.circular(8.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4.r,
                          offset: Offset(0, 2.h),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.reportIssueUploadButton,
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Icon(
                          Icons.cloud_upload_outlined,
                          size: 18.w,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (selectedImage != null)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: Image.file(selectedImage!, fit: BoxFit.cover),
              ),
            ),
          if (selectedImage != null)
            Positioned(
              top: 8.h,
              right: 8.w,
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  width: 24.w,
                  height: 24.w,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.close, size: 16.w, color: Colors.white),
                ),
              ),
            ),
          if (selectedImage != null)
            Positioned(
              bottom: 8.h,
              right: 8.w,
              child: GestureDetector(
                onTap: onUpload,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brandRed,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.edit, size: 14.w, color: Colors.white),
                      SizedBox(width: 4.w),
                      Text(
                        'Change',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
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
                color: AppColors.lightBlack,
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
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4.r,
            offset: Offset(0, -2.h),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Title
          Positioned(
            top: 26.h,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'Upload From',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  color: AppColors.lightBlack,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.18,
                ),
              ),
            ),
          ),
          // Close button
          Positioned(
            top: 24.h,
            right: 20.w,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: SizedBox(
                width: 26.6.w,
                height: 26.6.w,
                child: Icon(
                  Icons.close,
                  size: 25.w,
                  color: AppColors.lightBlack,
                ),
              ),
            ),
          ),
          // Camera and Files options
          Positioned(
            top: 78.h,
            left: 0,
            right: 0,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Camera option
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(ImageSource.camera),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 56.w,
                          height: 56.w,
                          alignment: Alignment.center,
                          child: Image.asset(
                            'assets/icons/social/solar_camera_bold.png',
                            width: 56.w,
                            height: 56.w,
                            color: AppColors.lightBlack,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.camera_alt,
                                size: 56.w,
                                color: AppColors.lightBlack,
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Camera',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 12.sp,
                            color: AppColors.lightBlack,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.12,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.lightBlack,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 86.w),
                  // Files option
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(ImageSource.gallery),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 56.w,
                          height: 56.w,
                          alignment: Alignment.center,
                          child: Image.asset(
                            'assets/icons/social/solar_file_bold.png',
                            width: 56.w,
                            height: 56.w,
                            color: AppColors.lightBlack,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.folder,
                                size: 56.w,
                                color: AppColors.lightBlack,
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Files',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 12.sp,
                            color: AppColors.lightBlack,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.12,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.lightBlack,
                          ),
                        ),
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
