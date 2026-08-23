import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/usecases/upload_file.dart';
import 'package:mr_amani_customer_app/features/social_profile/domain/usecases/create_social_profile.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';

/// Page for setting up personal profile
/// Allows user to add profile picture and name
class SocialPersonalProfileSetupPage extends StatefulWidget {
  const SocialPersonalProfileSetupPage({super.key});

  @override
  State<SocialPersonalProfileSetupPage> createState() =>
      _SocialPersonalProfileSetupPageState();
}

class _SocialPersonalProfileSetupPageState
    extends State<SocialPersonalProfileSetupPage> {
  final TextEditingController _nameController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  File? _profileImage;
  bool _isSubmitting = false;
  String? _nameError;

  // Use cases
  final CreateSocialProfile _createSocialProfile = sl<CreateSocialProfile>();
  final UploadFile _uploadFile = sl<UploadFile>();

  @override
  void initState() {
    super.initState();
    // Add listener to clear validation error when user types
    _nameController.addListener(() {
      if (_nameError != null && _nameController.text.trim().isNotEmpty) {
        setState(() {
          _nameError = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  /// Validates the form
  bool _validateForm() {
    bool isValid = true;

    // Validate name
    if (_nameController.text.trim().isEmpty) {
      setState(() {
        _nameError = 'Name is required';
      });
      isValid = false;
    } else if (_nameController.text.trim().length < 2) {
      setState(() {
        _nameError = 'Name must be at least 2 characters';
      });
      isValid = false;
    }

    return isValid;
  }

  /// Handles form submission
  Future<void> _handleSubmit() async {
    // Validate form
    if (!_validateForm()) {
      return;
    }

    if (_isSubmitting) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Get user ID
      final userIdString = await TokenStorage.getUserId();
      if (userIdString == null || userIdString.isEmpty) {
        if (mounted) {
          setState(() {
            _isSubmitting = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('User ID not found. Please login again.'),
            ),
          );
        }
        return;
      }

      final userId = int.tryParse(userIdString);
      if (userId == null) {
        if (mounted) {
          setState(() {
            _isSubmitting = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invalid user ID. Please login again.'),
            ),
          );
        }
        return;
      }

      // Upload profile image if selected
      String? profileImageUrl;
      if (_profileImage != null) {
        final uploadResult = await _uploadFile(_profileImage!.path);
        profileImageUrl = uploadResult.fold(
          (failure) {
            if (mounted) {
              setState(() {
                _isSubmitting = false;
              });
            }
            return null;
          },
          (uploadedFile) => uploadedFile.location.isNotEmpty
              ? uploadedFile.location
              : uploadedFile.url,
        );

        if (profileImageUrl == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Failed to upload profile image')),
            );
          }
          return;
        }
      }

      // Create profile
      final result = await _createSocialProfile(
        CreateSocialProfileParams(
          userId: userId,
          pageType: 'Personal',
          name: _nameController.text.trim(),
          profileImage: profileImageUrl,
          status: true,
        ),
      );

      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });

        result.fold(
          (failure) {
            // Error is handled by error interceptor which shows snackbar
          },
          (response) {
            if (response.success) {
              if (context.mounted) {
                context.read<ProfileProvider>().loadProfilePages();
              }
              // Navigate to next page on success
              context.push(AppRoutes.socialPersonalProfileComplete);
            } else {
              // Show error if response is not successful
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(response.message ?? 'Failed to create profile'),
                ),
              );
            }
          },
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('An error occurred: $e')));
      }
    }
  }

  Future<void> _pickProfileImage() async {
    await _showUploadBottomSheet(context);
  }

  Future<void> _showUploadBottomSheet(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _UploadFromBottomSheet(),
    );

    if (source != null) {
      try {
        final XFile? image = await _imagePicker.pickImage(
          source: source,
          maxWidth: 800,
          maxHeight: 800,
          imageQuality: 85,
        );

        if (image != null && mounted) {
          final croppedFile = await ImageCropper().cropImage(
            sourcePath: image.path,
            aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
            compressQuality: 90,
            uiSettings: [
              AndroidUiSettings(
                toolbarTitle: 'Crop Profile Picture',
                toolbarColor: const Color(0xFF353536),
                toolbarWidgetColor: Colors.white,
                cropStyle: CropStyle.circle,
              ),
              IOSUiSettings(
                title: 'Crop Profile Picture',
                cropStyle: CropStyle.circle,
              ),
            ],
          );

          if (croppedFile != null && mounted) {
            setState(() {
              _profileImage = File(croppedFile.path);
            });
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unable to select image. Please try again.'),
            ),
          );
        }
      }
    }
  }

  Future<void> _showProfileSelectionDialog(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => const _ProfileSelectionBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final title =
        localizations.translate('socialPersonalProfileSetupTitle') ??
        'Personal';
    final pageTitle =
        localizations.translate('socialPersonalProfileSetupPageTitle') ??
        'Get started with personal profile';
    final description =
        localizations.translate('socialPersonalProfileSetupDescription') ??
        'Get creative by adding a profile picture and name. You can edit this later.';
    final learnMore =
        localizations.translate('socialPersonalProfileSetupLearnMore') ??
        'Learn more';
    final nameLabel =
        localizations.translate('socialPersonalProfileSetupNameLabel') ??
        'Name';
    final nameHint =
        localizations.translate('socialPersonalProfileSetupNameHint') ??
        'profile name';
    final nameHelper =
        localizations.translate('socialPersonalProfileSetupNameHelper') ??
        'This is your display name when you post, comment or do anything under this profile.';
    final seeAllOptions =
        localizations.translate('socialPersonalProfileSetupSeeAllOptions') ??
        'See all options';
    final nextButtonLabel =
        localizations.translate('socialPersonalProfileSetupNext') ?? 'Next';

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header - fixed at top
            _Header(title: title),
            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: 40.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 30.h),
                    // Page title
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          pageTitle,
                          style: AppTypography.h6.copyWith(
                            fontSize: 18.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.2,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    // Description with learn more link
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: RichText(
                        text: TextSpan(
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 12.sp,
                            color: const Color(0xFFA4A4A4),
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                            height: 1.4,
                          ),
                          children: [
                            TextSpan(text: description),
                            WidgetSpan(
                              child: GestureDetector(
                                onTap: () {
                                  // TODO: Navigate to learn more page or show dialog
                                },
                                child: ShaderMask(
                                  shaderCallback: (bounds) =>
                                      const LinearGradient(
                                        colors: [
                                          AppColors.dashboardPink,
                                          AppColors.dashboardOrange,
                                        ],
                                      ).createShader(bounds),
                                  child: Text(
                                    ' $learnMore',
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                      color: Colors.white,
                                      decorationColor:
                                          AppColors.dashboardOrange,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 40.h),
                    // Profile picture picker
                    Center(
                      child: GestureDetector(
                        onTap: _pickProfileImage,
                        child: Stack(
                          children: [
                            Container(
                              width: 200.w,
                              height: 200.w,
                              decoration: BoxDecoration(
                                color: const Color(0xFF353536),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF111111),
                                  width: 4.w,
                                ),
                              ),
                              child: _profileImage != null
                                  ? ClipOval(
                                      child: Image.file(
                                        _profileImage!,
                                        fit: BoxFit.cover,
                                        width: 200.w,
                                        height: 200.w,
                                      ),
                                    )
                                  : Image.asset(
                                      'assets/icons/social/social_profile.webp',
                                      fit: BoxFit.cover,
                                    ),
                            ),
                            // Camera icon button
                            Positioned(
                              right: 5,
                              bottom: 5,
                              child: Container(
                                width: 50.w,
                                height: 50.w,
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
                                  color: Colors.white,
                                  size: 25.w,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    // Name input field
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nameLabel,
                            style: AppTypography.bodyLarge.copyWith(
                              fontSize: 16.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 22.h),
                          AppTextField(
                            hintText: nameHint,
                            controller: _nameController,
                            fillColor: const Color(0xFF2A2A2A),
                            borderColor: _nameError != null
                                ? Colors.red
                                : const Color(0xFF2A2A2A),
                            focusedBorderColor: _nameError != null
                                ? Colors.red
                                : const Color(0xFF2A2A2A),
                            textColor: const Color(0xFFA4A4A4),
                            height: 48.h,
                          ),
                          if (_nameError != null) ...[
                            SizedBox(height: 4.h),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                _nameError!,
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 10.sp,
                                  color: Colors.red,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ],
                          SizedBox(height: _nameError != null ? 6.h : 10.h),
                          Text(
                            nameHelper,
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 9.sp,
                              color: const Color(0xFFA4A4A4),
                              fontWeight: FontWeight.w400,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 80.h),
                    // Progress indicators
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 8.h,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.dashboardPink,
                                    AppColors.dashboardOrange,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Container(
                              height: 8.h,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2A2A2A),
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),
                    // Bottom buttons
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Row(
                        children: [
                          // See all options button
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                _showProfileSelectionDialog(context);
                              },
                              child: Container(
                                height: 48.h,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: AppColors.dashboardPink,
                                    width: 1.w,
                                  ),
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  seeAllOptions,
                                  style: AppTypography.bodyLarge.copyWith(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.dashboardPink,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          // Next button
                          Expanded(
                            child: GestureDetector(
                              onTap: _isSubmitting ? null : _handleSubmit,
                              child: Container(
                                height: 48.h,
                                decoration: BoxDecoration(
                                  gradient: _isSubmitting
                                      ? null
                                      : const LinearGradient(
                                          colors: [
                                            AppColors.dashboardPink,
                                            AppColors.dashboardOrange,
                                          ],
                                        ),
                                  color: _isSubmitting
                                      ? Colors.grey.withValues(alpha: 0.5)
                                      : null,
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                alignment: Alignment.center,
                                child: _isSubmitting
                                    ? SizedBox(
                                        width: 20.w,
                                        height: 20.w,
                                        child: const ThemedLoader(
                                          useLightColor: true,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        nextButtonLabel,
                                        style: AppTypography.bodyLarge.copyWith(
                                          fontSize: 16.sp,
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
              fontSize: 16.sp,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet for selecting profile type (Personal or Professional)
class _ProfileSelectionBottomSheet extends StatefulWidget {
  const _ProfileSelectionBottomSheet();

  @override
  State<_ProfileSelectionBottomSheet> createState() =>
      _ProfileSelectionBottomSheetState();
}

class _ProfileSelectionBottomSheetState
    extends State<_ProfileSelectionBottomSheet> {
  String _selectedOption = 'personal'; // Default to personal

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final title =
        localizations.translate('socialProfileSelectionDialogTitle') ??
        'Select an option to learn more';
    final personalTitle =
        localizations.translate('socialProfileSelectionPersonalTitle') ??
        'Create a personal profile';
    final personalDescription =
        localizations.translate('socialProfileSelectionPersonalDescription') ??
        'Start fresh with a new friends list.';
    final professionalTitle =
        localizations.translate('socialProfileSelectionProfessionalTitle') ??
        'Create a public page';
    final professionalDescription =
        localizations.translate(
          'socialProfileSelectionProfessionalDescription',
        ) ??
        'Start fresh and build a public presence.';
    final nextButtonLabel =
        localizations.translate('socialPersonalProfileSetupNext') ?? 'Next';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Padding(
              padding: EdgeInsets.fromLTRB(135.w, 10.h, 135.w, 0),
              child: Container(
                height: 6.h,
                width: 120.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
            ),
            SizedBox(height: 17.h),
            // Title
            Text(
              title,
              style: AppTypography.bodyLarge.copyWith(
                fontSize: 16.sp,
                color: Colors.white,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
            SizedBox(height: 23.h),
            // Options container
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Container(
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF353536),
                  borderRadius: BorderRadius.circular(18.r),
                ),
                child: Column(
                  children: [
                    // Personal profile option
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedOption = 'personal';
                        });
                      },
                      child: Container(
                        height: 33.h,
                        padding: EdgeInsets.symmetric(horizontal: 0),
                        child: Row(
                          children: [
                            // Person icon
                            Container(
                              width: 24.w,
                              height: 24.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.dashboardPink.withValues(
                                  alpha: 0.2,
                                ),
                              ),
                              child: Icon(
                                Icons.person_outline,
                                size: 14.w,
                                color: AppColors.dashboardPink,
                              ),
                            ),
                            SizedBox(width: 14.w),
                            // Text content
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    personalTitle,
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontSize: 14.sp,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.2,
                                      height: 1.4,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    personalDescription,
                                    style: AppTypography.bodySmall.copyWith(
                                      fontSize: 8.sp,
                                      color: const Color(0xFFA4A4A4),
                                      fontWeight: FontWeight.w500,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 10.w),
                            // Radio button
                            Container(
                              width: 14.w,
                              height: 14.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _selectedOption == 'personal'
                                      ? AppColors.dashboardPink
                                      : Colors.white.withValues(alpha: 0.3),
                                  width: 1.5.w,
                                ),
                                color: _selectedOption == 'personal'
                                    ? Colors.transparent
                                    : Colors.transparent,
                              ),
                              child: _selectedOption == 'personal'
                                  ? Container(
                                      margin: EdgeInsets.all(3.w),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: const LinearGradient(
                                          colors: [
                                            AppColors.dashboardPink,
                                            AppColors.dashboardOrange,
                                          ],
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    // Divider
                    Container(height: 1.h, color: const Color(0xFF2A2A2A)),
                    SizedBox(height: 20.h),
                    // Professional profile option
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedOption = 'professional';
                        });
                      },
                      child: Container(
                        height: 33.h,
                        padding: EdgeInsets.symmetric(horizontal: 0),
                        child: Row(
                          children: [
                            // Flag icon
                            Container(
                              width: 24.w,
                              height: 24.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.dashboardPink.withValues(
                                  alpha: 0.2,
                                ),
                              ),
                              child: Icon(
                                Icons.flag_outlined,
                                size: 14.w,
                                color: AppColors.dashboardPink,
                              ),
                            ),
                            SizedBox(width: 14.w),
                            // Text content
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    professionalTitle,
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontSize: 14.sp,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.2,
                                      height: 1.4,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    professionalDescription,
                                    style: AppTypography.bodySmall.copyWith(
                                      fontSize: 8.sp,
                                      color: const Color(0xFFA4A4A4),
                                      fontWeight: FontWeight.w500,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 10.w),
                            // Radio button
                            Container(
                              width: 14.w,
                              height: 14.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _selectedOption == 'professional'
                                      ? AppColors.dashboardPink
                                      : Colors.white.withValues(alpha: 0.3),
                                  width: 1.5.w,
                                ),
                                color: _selectedOption == 'professional'
                                    ? Colors.transparent
                                    : Colors.transparent,
                              ),
                              child: _selectedOption == 'professional'
                                  ? Container(
                                      margin: EdgeInsets.all(3.w),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: const LinearGradient(
                                          colors: [
                                            AppColors.dashboardPink,
                                            AppColors.dashboardOrange,
                                          ],
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 21.h),
            // Next button
            GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
                if (_selectedOption == 'professional') {
                  // Pop current route and push new one to replace it
                  context.pop();
                  context.push(AppRoutes.socialProfessionalProfileSetup);
                }
                // If personal is selected, just close the dialog (user is already on personal page)
              },
              child: Container(
                width: 172.w,
                height: 51.h,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.dashboardPink,
                      AppColors.dashboardOrange,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                alignment: Alignment.center,
                child: Text(
                  nextButtonLabel,
                  style: AppTypography.bodyLarge.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet for selecting upload source (Camera or Files)
class _UploadFromBottomSheet extends StatelessWidget {
  const _UploadFromBottomSheet();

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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
