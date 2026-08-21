import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/utils/professional_profile_wizard_state.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/usecases/upload_file.dart';

import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Page for customising professional profile page
/// Allows user to add profile picture
class SocialProfessionalProfileCustomisePage extends StatefulWidget {
  const SocialProfessionalProfileCustomisePage({super.key, this.pageName});

  final String? pageName;

  @override
  State<SocialProfessionalProfileCustomisePage> createState() =>
      _SocialProfessionalProfileCustomisePageState();
}

class _SocialProfessionalProfileCustomisePageState
    extends State<SocialProfessionalProfileCustomisePage> {
  final ImagePicker _imagePicker = ImagePicker();
  File? _profileImage;
  File? _coverImage;

  String? _selectedAssetCover;
  bool _isUploading = false;

  final UploadFile _uploadFile = sl<UploadFile>();

  Future<void> _uploadAndContinue(BuildContext context) async {
    if (_isUploading) return;
    setState(() => _isUploading = true);

    final wizard = ProfessionalProfileWizardState.instance;
    String? profileUrl;
    String? coverUrl;

    if (_profileImage != null) {
      final r = await _uploadFile(_profileImage!.path);
      profileUrl = r.fold(
        (_) => null,
        (f) => f.location.isNotEmpty ? f.location : f.url,
      );
    }
    if (_coverImage != null) {
      final r = await _uploadFile(_coverImage!.path);
      coverUrl = r.fold(
        (_) => null,
        (f) => f.location.isNotEmpty ? f.location : f.url,
      );
    }

    wizard.profileImageUrl = profileUrl;
    wizard.pageCoverImageUrl = coverUrl;

    if (!context.mounted) return;
    setState(() => _isUploading = false);
    context.push(AppRoutes.socialProfessionalProfileInviteFriends);
  }

  final List<String> _defaultCovers = [
    'assets/images/cover1.webp',
    'assets/images/cover2.webp',
    'assets/images/cover3.webp',
    'assets/images/cover4.webp',
    'assets/images/cover5.webp',
    'assets/images/cover6.webp',
    'assets/images/cover7.webp',
  ];

  Future<void> _pickProfileImage() async {
    await _showUploadBottomSheet(context, isCoverPhoto: false);
  }

  Future<void> _pickCoverImage() async {
    await _showUploadBottomSheet(context, isCoverPhoto: true);
  }

  Future<void> _openDefaultCoverSheet() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF111111),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      isScrollControlled: true,
      builder: (context) {
        String? selectedImage;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Choose Cover",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 16.h),

                    /// ✅ GRID
                    Flexible(
                      child: GridView.builder(
                        shrinkWrap: true,
                        itemCount: _defaultCovers.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12.w,
                          mainAxisSpacing: 12.h,
                          childAspectRatio: 2,
                        ),
                        itemBuilder: (context, index) {
                          final img = _defaultCovers[index];
                          final isSelected = selectedImage == img;

                          return GestureDetector(
                            onTap: () {
                              setModalState(() {
                                selectedImage = img;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFFFF467E)
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Stack(
                                children: [
                                  /// IMAGE
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10.r),
                                    child: Image.asset(
                                      img,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                    ),
                                  ),

                                  /// OVERLAY
                                  if (isSelected)
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          10.r,
                                        ),
                                        color: Colors.black.withValues(
                                          alpha: 0.4,
                                        ),
                                      ),
                                    ),

                                  /// RADIO
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Container(
                                      width: 20,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white),
                                        color: isSelected
                                            ? const Color(0xFFFF467E)
                                            : Colors.transparent,
                                      ),
                                      child: isSelected
                                          ? const Icon(
                                              Icons.check,
                                              size: 14,
                                              color: Colors.white,
                                            )
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    SizedBox(height: 20.h),

                    /// APPLY BUTTON
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: selectedImage == null
                            ? null
                            : () {
                                Navigator.pop(context, selectedImage);
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF467E),
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        child: Text("Apply", style: TextStyle(fontSize: 16.sp)),
                      ),
                    ),

                    SizedBox(height: 10.h),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (selected != null && mounted) {
      setState(() {
        _coverImage = null; // ✅ clear file
        _selectedAssetCover = selected; // ✅ set asset
      });
    }
  }

  Future<void> _showUploadBottomSheet(
    BuildContext context, {
    required bool isCoverPhoto,
  }) async {
    final result = await showModalBottomSheet<dynamic>(
      // ✅ FIX
      context: context,
      backgroundColor: Colors.transparent,
      // builder: (ctx) => const _UploadFromBottomSheet(),
      builder: (ctx) => _UploadFromBottomSheet(
        isCoverPhoto: isCoverPhoto, // ✅ PASS HERE
      ),
    );

    if (result == null) return;

    // ✅ DEFAULT COVER
    if (result == 'default') {
      await _openDefaultCoverSheet();
      return;
    }

    // ✅ CAMERA / GALLERY
    if (result is ImageSource) {
      try {
        final XFile? image = await _imagePicker.pickImage(
          source: result,
          maxWidth: isCoverPhoto ? 1200 : 800,
          maxHeight: isCoverPhoto ? 600 : 800,
          imageQuality: 85,
        );

        if (image != null && mounted) {
          final croppedFile = await ImageCropper().cropImage(
            sourcePath: image.path,
            aspectRatio: CropAspectRatio(
              ratioX: isCoverPhoto ? 2 : 1,
              ratioY: isCoverPhoto ? 1 : 1,
            ),
            compressQuality: 90,
            uiSettings: [
              AndroidUiSettings(
                toolbarTitle: isCoverPhoto
                    ? 'Crop Cover Photo'
                    : 'Crop Profile Picture',
                toolbarColor: const Color(0xFF353536),
                toolbarWidgetColor: Colors.white,
                cropStyle: isCoverPhoto
                    ? CropStyle.rectangle
                    : CropStyle.circle,
              ),
              IOSUiSettings(
                title: isCoverPhoto
                    ? 'Crop Cover Photo'
                    : 'Crop Profile Picture',
                cropStyle: isCoverPhoto
                    ? CropStyle.rectangle
                    : CropStyle.circle,
              ),
            ],
          );

          if (croppedFile != null && mounted) {
            setState(() {
              if (isCoverPhoto) {
                _coverImage = File(croppedFile.path);
                _selectedAssetCover = null; // ✅ clear default
              } else {
                _profileImage = File(croppedFile.path);
              }
            });
          }
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unable to select image. Please try again.'),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final title =
        localizations.translate('socialProfessionalProfileCustomiseTitle') ??
        'Professional';
    final pageTitle =
        localizations.translate(
          'socialProfessionalProfileCustomisePageTitle',
        ) ??
        'Customise your page';
    final description =
        localizations.translate(
          'socialProfessionalProfileCustomiseDescription',
        ) ??
        'Your profile picture is one of the first things that people see. Try using your logo or a simple image that people can easily associate with you.';
    final nextButtonLabel =
        localizations.translate('socialProfessionalProfileCustomiseNext') ??
        'Next';
    final pageName = widget.pageName ?? 'page';

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header
            _Header(title: title),
            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: 40.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 15.h),
                    // Page title
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        pageTitle,
                        style: AppTypography.h5.copyWith(
                          fontSize: 20.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                          height: 1.4,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    // Description
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        description,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 12.sp,
                          color: const Color(0xFFA4A4A4),
                          fontWeight: FontWeight.w400,
                          height: 1.4,
                        ),
                      ),
                    ),
                    SizedBox(height: 18.h),
                    // Cover photo and profile image section
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        children: [
                          // Cover photo container with rounded top corners
                          SizedBox(
                            width: double.infinity,
                            height: 182.h,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                // Cover photo
                                GestureDetector(
                                  onTap: _pickCoverImage,
                                  child: Container(
                                    width: double.infinity,
                                    height: 182.h,
                                    // decoration: BoxDecoration(
                                    //   color: const Color(0xFF353536),
                                    //   borderRadius: BorderRadius.only(
                                    //     topLeft: Radius.circular(30.r),
                                    //     topRight: Radius.circular(30.r),
                                    //   ),
                                    //   image: _coverImage != null
                                    //       ? DecorationImage(
                                    //           image: FileImage(_coverImage!),
                                    //           fit: BoxFit.cover,
                                    //         )
                                    //       : null,
                                    // ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF353536),
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(30.r),
                                        topRight: Radius.circular(30.r),
                                      ),
                                      image: _coverImage != null
                                          ? DecorationImage(
                                              image: FileImage(_coverImage!),
                                              fit: BoxFit.cover,
                                            )
                                          : _selectedAssetCover != null
                                          ? DecorationImage(
                                              image: AssetImage(
                                                _selectedAssetCover!,
                                              ),
                                              fit: BoxFit.cover,
                                            )
                                          : null,
                                    ),
                                  ),
                                ),
                                // Cover photo camera button (bottom-right of cover)
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: GestureDetector(
                                    onTap: _pickCoverImage,
                                    child: Container(
                                      width: 40.w,
                                      height: 40.w,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF111111),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.camera_alt,
                                        size: 20.w,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Profile image circle (overlapping bottom-center of cover)
                          Transform.translate(
                            offset: Offset(
                              0,
                              -100.h,
                            ), // Half outside the container
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Profile image circle
                                GestureDetector(
                                  onTap: _pickProfileImage,
                                  child: Container(
                                    width: 200.w,
                                    height: 200.w,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF353536),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFF111111),
                                        width: 4.w,
                                      ),
                                      image: _profileImage != null
                                          ? DecorationImage(
                                              image: FileImage(_profileImage!),
                                              fit: BoxFit.cover,
                                            )
                                          : null,
                                    ),
                                    child: _profileImage == null
                                        ? Image.asset(
                                            'assets/icons/social/social_profile.webp',
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                  ),
                                ),
                                // Profile picture camera button (bottom-right)
                                Positioned(
                                  bottom: 5,
                                  right: 15,
                                  child: GestureDetector(
                                    onTap: _pickProfileImage,
                                    child: Container(
                                      width: 40.w,
                                      height: 40.w,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF353536),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: const Color(0xFF111111),
                                          width: 4.w,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.camera_alt,
                                        size: 20.w,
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
                    SizedBox(height: 20.h), // Space after profile picture
                    // Page name
                    Text(
                      pageName,
                      style: AppTypography.h6.copyWith(
                        fontSize: 20.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 40.h),
                  ],
                ),
              ),
            ),
            // Next button - fixed at bottom
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 40.h),
              child: GestureDetector(
                onTap: _isUploading ? null : () => _uploadAndContinue(context),
                child: Container(
                  width: double.infinity,
                  height: 48.h,
                  decoration: BoxDecoration(
                    gradient: _isUploading
                        ? null
                        : const LinearGradient(
                            colors: [
                              AppColors.dashboardPink,
                              AppColors.dashboardOrange,
                            ],
                          ),
                    color: _isUploading
                        ? Colors.grey.withValues(alpha: 0.5)
                        : null,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    nextButtonLabel,
                    style: AppTypography.bodyLarge.copyWith(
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

/// Header widget with back button and title
class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              height: 40.w,
              width: 40.w,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 18.w,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            title,
            style: AppTypography.bodyLarge.copyWith(
              fontSize: 15.sp,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet for uploading profile image
class _UploadFromBottomSheet extends StatelessWidget {
  const _UploadFromBottomSheet({required this.isCoverPhoto});

  final bool isCoverPhoto;

  // const _UploadFromBottomSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 191.h,
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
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
                  color: Colors.white,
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
                child: Icon(Icons.close, size: 25.w, color: Colors.white),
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
                // mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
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
                            'assets/icons/social/solar_camera_bold.webp',
                            width: 56.w,
                            height: 56.w,
                            color: Colors.white,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.camera_alt,
                                size: 56.w,
                                color: Colors.white,
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Camera',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 12.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.12,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 76.w),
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
                            'assets/icons/social/solar_file_bold.webp',
                            width: 56.w,
                            height: 56.w,
                            color: Colors.white,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.folder,
                                size: 56.w,
                                color: Colors.white,
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Files',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 12.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.12,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // SizedBox(width: isCoverPhoto ? 40.w : 86.w),

                  // ADD NEW OPTION
                  // GestureDetector(
                  //   onTap: () => Navigator.of(context).pop('default'),
                  //   child: Column(
                  //     children: [
                  //       Container(
                  //         width: 56.w,
                  //         height: 56.w,
                  //         alignment: Alignment.center,
                  //         child: Icon(Icons.image, size: 40.w, color: Colors.white),
                  //       ),
                  //       SizedBox(height: 4.h),
                  //       Text(
                  //         'Choose Cover',
                  //         style: AppTypography.bodyMedium.copyWith(
                  //           fontSize: 12.sp,
                  //           color: Colors.white,
                  //           decoration: TextDecoration.underline,
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  if (isCoverPhoto) ...[
                    // SizedBox(width: 40.w), // spacing adjust
                    SizedBox(width: 76.w),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop('default'),
                      child: Column(
                        children: [
                          Container(
                            width: 56.w,
                            height: 56.w,
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.image,
                              size: 40.w,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Choose Cover',
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 12.sp,
                              color: Colors.white,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
