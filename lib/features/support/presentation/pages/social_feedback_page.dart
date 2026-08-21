import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/usecases/upload_file.dart';
import 'package:mr_amani_customer_app/features/support/presentation/providers/feedback_provider.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';

class SocialFeedbackPage extends StatefulWidget {
  const SocialFeedbackPage({super.key});

  @override
  State<SocialFeedbackPage> createState() => _SocialFeedbackPageState();
}

class _SocialFeedbackPageState extends State<SocialFeedbackPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  final UploadFile _uploadFile = di.sl<UploadFile>();
  late final FeedbackProvider _feedbackProvider;
  File? _selectedImage;
  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    _feedbackProvider = di.sl<FeedbackProvider>();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSend() async {
    if (_titleController.text.trim().isEmpty) {
      AppSnackbar.showError('Please enter a title', context: context);
      return;
    }

    if (_descriptionController.text.trim().isEmpty) {
      AppSnackbar.showError('Please enter a description', context: context);
      return;
    }

    String? uploadedUrl;
    if (_selectedImage != null) {
      uploadedUrl = await _uploadSelectedImage();
      if (uploadedUrl == null) {
        return;
      }
    }

    final isSuccess = await _feedbackProvider.submitFeedback(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      screenshotsOrRecording: uploadedUrl,
      status: true,
    );

    if (!mounted) return;

    if (isSuccess) {
      AppSnackbar.showSuccess('Feedback sent successfully', context: context);
      _titleController.clear();
      _descriptionController.clear();
      setState(() {
        _selectedImage = null;
      });
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          context.pop();
        }
      });
    } else {
      final errorMessage =
          _feedbackProvider.error?.message ?? 'Failed to send feedback';
      AppSnackbar.showError(errorMessage, context: context);
    }
  }

  Future<String?> _uploadSelectedImage() async {
    if (_selectedImage == null) {
      return null;
    }

    setState(() {
      _isUploadingImage = true;
    });

    try {
      final result = await _uploadFile(_selectedImage!.path);
      if (!mounted) {
        return null;
      }

      return result.fold((failure) {
        AppSnackbar.showError(
          'Failed to upload image: ${failure.message}',
          context: context,
        );
        return null;
      }, (uploadedFile) => uploadedFile.url);
    } catch (error) {
      if (mounted) {
        AppSnackbar.showError(
          'Failed to upload image: $error',
          context: context,
        );
      }
      return null;
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingImage = false;
        });
      }
    }
  }

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => const _UploadFromBottomSheet(),
    );

    if (source == null) {
      return;
    }

    try {
      final image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (error) {
      if (mounted) {
        AppSnackbar.showError('Failed to pick image: $error', context: context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _feedbackProvider,
      child: Scaffold(
        backgroundColor: const Color(0xFF111111),
        body: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            child: Column(
              children: [
                SizedBox(height: 20.h),
                Row(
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
                          size: 18.w,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          'Send feedback',
                          style: GoogleFonts.inter(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 40.w),
                  ],
                ),
                SizedBox(height: 22.h),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 78.h,
                          width: 355.w,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2A2A2A),
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          child: TextField(
                            controller: _titleController,
                            style: GoogleFonts.poppins(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w400,
                              color: Colors.white,
                              height: 24 / 16,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Title',
                              hintStyle: GoogleFonts.poppins(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFFA4A4A4),
                                height: 24 / 16,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              disabledBorder: InputBorder.none,
                              errorBorder: InputBorder.none,
                              focusedErrorBorder: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        SizedBox(height: 16.h),
                        GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            height: 94.h,
                            width: 355.w,
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2A2A2A),
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                            child: Column(
                              children: [
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      _selectedImage == null
                                          ? 'Screenshots or recording (optional)'
                                          : _selectedImage!.path
                                                .split('/')
                                                .last,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w400,
                                        color: _selectedImage == null
                                            ? const Color(0xFFA4A4A4)
                                            : Colors.white,
                                        height: 24 / 16,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                GestureDetector(
                                  onTap: _pickImage,
                                  child: Container(
                                    width: 46.w,
                                    height: 46.w,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF111111),
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                    child: Icon(
                                      Icons.add_photo_alternate_outlined,
                                      color: Colors.white,
                                      size: 24.w,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_selectedImage != null) ...[
                          SizedBox(height: 10.h),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10.r),
                            child: Image.file(
                              _selectedImage!,
                              height: 90.h,
                              width: 90.w,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ],
                        SizedBox(height: 16.h),
                        Container(
                          height: 190.h,
                          width: 355.w,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2A2A2A),
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          child: TextField(
                            controller: _descriptionController,
                            maxLines: null,
                            expands: true,
                            textAlignVertical: TextAlignVertical.top,
                            style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w400,
                              color: Colors.white,
                              height: 24 / 16,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Description',
                              hintStyle: GoogleFonts.poppins(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFFA4A4A4),
                                height: 24 / 16,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              disabledBorder: InputBorder.none,
                              errorBorder: InputBorder.none,
                              focusedErrorBorder: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        SizedBox(height: 158.h),
                        Consumer<FeedbackProvider>(
                          builder: (context, provider, _) {
                            final isBusy =
                                provider.isSubmitting || _isUploadingImage;
                            return GestureDetector(
                              onTap: isBusy ? null : _handleSend,
                              child: Container(
                                height: 48.h,
                                width: 355.w,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 12.h,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      AppColors.dashboardPink,
                                      AppColors.dashboardOrange,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                alignment: Alignment.center,
                                child: isBusy
                                    ? SizedBox(
                                        width: 20.w,
                                        height: 20.w,
                                        child: const ThemedLoader(
                                          useLightColor: true,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        'Send',
                                        style: GoogleFonts.inter(
                                          fontSize: 20.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 20.h),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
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
      height: 190.h,
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        children: [
          SizedBox(height: 16.h),
          Text(
            'Upload From',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 16.sp,
            ),
          ),
          SizedBox(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _UploadSourceItem(
                icon: Icons.camera_alt_outlined,
                label: 'Camera',
                onTap: () => Navigator.of(context).pop(ImageSource.camera),
              ),
              _UploadSourceItem(
                icon: Icons.photo_library_outlined,
                label: 'Gallery',
                onTap: () => Navigator.of(context).pop(ImageSource.gallery),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UploadSourceItem extends StatelessWidget {
  const _UploadSourceItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: Colors.white, size: 24.w),
          ),
          SizedBox(height: 8.h),
          Text(
            label,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
