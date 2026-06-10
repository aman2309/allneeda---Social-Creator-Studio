import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_phone_field.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'profile_detail_page.dart';

class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({super.key, this.profile});

  final ProfileDetailViewData? profile;

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _dobController;
  late final TextEditingController _genderController;
  late final TextEditingController _languageController;

  String _countryCode = '+91';
  File? _selectedAvatarFile;
  final ImagePicker _imagePicker = ImagePicker();

  ProfileDetailViewData get _initialData =>
      widget.profile ?? ProfileDetailViewData.fallback;

  @override
  void initState() {
    super.initState();
    final data = _initialData;
    _nameController = TextEditingController(text: data.fullName);
    _phoneController = TextEditingController(text: data.contactNumber);
    _addressController = TextEditingController(text: data.address);
    _dobController = TextEditingController(text: data.dateOfBirth);
    _genderController = TextEditingController(text: data.gender);
    _languageController = TextEditingController(text: data.preferredLanguage);
    if (data.contactNumber.startsWith('+')) {
      final parts = data.contactNumber.split(' ');
      if (parts.length > 1) {
        _countryCode = parts.first;
        _phoneController.text = parts.sublist(1).join(' ');
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _dobController.dispose();
    _genderController.dispose();
    _languageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h),
              Row(
                children: [
                  SizedBox(
                    width: 40.w,
                    height: 40.w,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12.r),
                        onTap: () => context.pop(),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          size: 20.w,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Edit Profile',
                        style: AppTypography.h4.copyWith(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 40.w),
                ],
              ),
              SizedBox(height: 20.h),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: _EditableAvatar(
                          initials: _initialData.avatarInitials,
                          avatarPath: _initialData.avatarPath,
                          selectedFile: _selectedAvatarFile,
                          onTap: _pickProfileImage,
                        ),
                      ),
                      SizedBox(height: 28.h),
                      AppTextField(
                        label: 'Full Name',
                        controller: _nameController,
                        hintText: 'Full Name',
                      ),
                      SizedBox(height: 20.h),
                      AppPhoneField(
                        label: 'Contact Number',
                        controller: _phoneController,
                        initialCountryCode: _countryCode,
                        onCountryCodeChanged: (value) => _countryCode = value,
                      ),
                      SizedBox(height: 20.h),
                      AppTextField(
                        label: 'Address',
                        controller: _addressController,
                        hintText: 'Address',
                        maxLines: 3,
                        height: 110.h,
                      ),
                      SizedBox(height: 20.h),
                      AppTextField(
                        label: 'Date of Birth',
                        controller: _dobController,
                        readOnly: true,
                        onTap: _onPickDate,
                        suffixIcon: Icon(
                          Icons.calendar_today_outlined,
                          size: 20.w,
                          color: const Color(0xFF8C8C8C),
                        ),
                      ),
                      SizedBox(height: 20.h),
                      AppTextField(
                        label: 'Gender',
                        controller: _genderController,
                        readOnly: true,
                        onTap: () => _onPickOption(
                          controller: _genderController,
                          title: 'Select Gender',
                          options: const ['Male', 'Female', 'Other'],
                        ),
                        suffixIcon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 24.w,
                          color: const Color(0xFF8C8C8C),
                        ),
                      ),
                      SizedBox(height: 20.h),
                      AppTextField(
                        label: 'Preferred Language',
                        controller: _languageController,
                        readOnly: true,
                        onTap: () => _onPickOption(
                          controller: _languageController,
                          title: 'Preferred Language',
                          options: const ['English', 'Arabic', 'Hindi'],
                        ),
                        suffixIcon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 24.w,
                          color: const Color(0xFF8C8C8C),
                        ),
                      ),
                      SizedBox(height: 32.h),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _onSave,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandRed,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15.r),
                            ),
                            elevation: 4,
                            shadowColor:
                                const Color(0xFF000000).withOpacity(0.2),
                          ),
                          child: Text(
                            'Save Changes',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onPickDate() async {
    final initialDate = _parseDate(_dobController.text) ?? DateTime(1992, 4, 19);
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (selectedDate != null) {
      _dobController.text = _formatDate(selectedDate);
    }
  }

  Future<void> _onPickOption({
    required TextEditingController controller,
    required String title,
    required List<String> options,
  }) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.h4.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightBlack,
                  ),
                ),
                SizedBox(height: 12.h),
                for (final option in options)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      option,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                    onTap: () => Navigator.of(context).pop(option),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (result != null) {
      controller.text = result;
    }
  }

  Future<void> _pickProfileImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source != null && mounted) {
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
                toolbarColor: AppColors.brandRed,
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
              _selectedAvatarFile = File(croppedFile.path);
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

  void _onSave() {
    final avatarPath = _selectedAvatarFile?.path ?? _initialData.avatarPath;
    final updatedProfile = ProfileDetailViewData(
      fullName: _nameController.text.trim(),
      email: _initialData.email,
      contactNumber: '$_countryCode ${_phoneController.text.trim()}',
      address: _addressController.text.trim(),
      dateOfBirth: _dobController.text.trim(),
      gender: _genderController.text.trim(),
      preferredLanguage: _languageController.text.trim(),
      avatarInitials: _initialData.avatarInitials,
      avatarPath: avatarPath,
    );

    context.pop(updatedProfile);
  }

  DateTime? _parseDate(String input) {
    final parts = input.split('/');
    if (parts.length == 3) {
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);
      if (day != null && month != null && year != null) {
        return DateTime(year, month, day);
      }
    }
    return null;
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }
}

class _EditableAvatar extends StatelessWidget {
  const _EditableAvatar({
    this.initials,
    this.avatarPath,
    this.selectedFile,
    this.onTap,
  });

  final String? initials;
  final String? avatarPath;
  final File? selectedFile;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasSelectedFile = selectedFile != null;
    final hasAssetPath =
        !hasSelectedFile && avatarPath != null && avatarPath!.isNotEmpty;
    final hasImage = hasSelectedFile || hasAssetPath;

    DecorationImage? decorationImage;
    if (hasSelectedFile) {
      decorationImage = DecorationImage(
        image: FileImage(selectedFile!),
        fit: BoxFit.cover,
      );
    } else if (hasAssetPath && avatarPath!.startsWith('assets/')) {
      decorationImage = DecorationImage(
        image: AssetImage(avatarPath!),
        fit: BoxFit.cover,
      );
    } else if (hasAssetPath) {
      try {
        decorationImage = DecorationImage(
          image: FileImage(File(avatarPath!)),
          fit: BoxFit.cover,
        );
      } catch (_) {
        // Fallback to no image
      }
    }

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 88.w,
            height: 88.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColors.brandRed.withOpacity(0.6),
                  AppColors.brandRed,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.brandRed.withOpacity(0.35),
                  blurRadius: 14.r,
                  offset: Offset(0, 6.h),
                ),
              ],
            ),
          ),
          Container(
            width: 78.w,
            height: 78.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              image: decorationImage,
            ),
            alignment: Alignment.center,
            child: hasImage
                ? null
                : Text(
                    (initials ?? 'VS').toUpperCase(),
                    style: AppTypography.h4.copyWith(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brandRed,
                    ),
                  ),
          ),
          Positioned(
            bottom: 6.h,
            right: 6.w,
            child: Container(
              width: 26.w,
              height: 26.w,
              decoration: BoxDecoration(
                color: AppColors.brandRed,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.brandRed.withOpacity(0.35),
                    blurRadius: 8.r,
                    offset: Offset(0, 4.h),
                  ),
                ],
              ),
              child: Icon(
                Icons.edit_outlined,
                size: 16.w,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


