import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/features/social_profile/presentation/widgets/profile_visibility_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/constants/toast_messages.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/url_util.dart';
import 'package:mr_amani_customer_app/core/utils/validators.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_phone_field.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/usecases/upload_file.dart';
import 'package:mr_amani_customer_app/features/hobby/presentation/providers/hobby_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Icon reflecting a field's current visibility policy.
IconData _visibilityIcon(ProfileFieldVisibility visibility) {
  switch (visibility) {
    case ProfileFieldVisibility.everyone:
      return Icons.public_outlined;
    case ProfileFieldVisibility.friends:
      return Icons.group_outlined;
    case ProfileFieldVisibility.onlyYou:
      return Icons.lock_outline;
  }
}

/// The rounded-square privacy-icon button shown next to each field.
class _VisibilityIconButton extends StatelessWidget {
  const _VisibilityIconButton({required this.visibility, required this.onTap});

  final ProfileFieldVisibility visibility;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52.w,
        height: 52.h,
        decoration: BoxDecoration(
          color: const Color(0xFF101010),
          borderRadius: BorderRadius.circular(16.r),
        ),
        alignment: Alignment.center,
        child: Icon(
          _visibilityIcon(visibility),
          size: 22.w,
          color: Colors.white,
        ),
      ),
    );
  }
}

class SocialProfileEditPage extends StatefulWidget {
  const SocialProfileEditPage({super.key});

  @override
  State<SocialProfileEditPage> createState() => _SocialProfileEditPageState();
}

class _SocialProfileEditPageState extends State<SocialProfileEditPage> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _dobController = TextEditingController();
  final _bioController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _hobbySearchController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();
  final UploadFile _uploadFile = di.sl<UploadFile>();

  String? _selectedPersonType;
  List<String> _selectedHobbies = [];
  String? _profileImageUrl;
  File? _selectedImageFile;
  bool _isLoading = true;
  bool _isSaving = false;
  String _selectedCountryCode = '+1';

  // Visibility policies: Everyone, Friends, Only Me
  ProfileFieldVisibility _firstNamePolicy = ProfileFieldVisibility.everyone;
  ProfileFieldVisibility _phoneNoPolicy = ProfileFieldVisibility.everyone;
  ProfileFieldVisibility _dobPolicy = ProfileFieldVisibility.everyone;
  ProfileFieldVisibility _emailPolicy = ProfileFieldVisibility.everyone;
  ProfileFieldVisibility _addressPolicy = ProfileFieldVisibility.everyone;
  ProfileFieldVisibility _hobbyPolicy = ProfileFieldVisibility.everyone;
  ProfileFieldVisibility _bioPolicy = ProfileFieldVisibility.everyone;
  ProfileFieldVisibility _personTypePolicy = ProfileFieldVisibility.everyone;

  static const List<String> _personTypeOptions = [
    'Family person',
    'Artist',
    'Shy',
    'Introvert',
  ];

  @override
  void initState() {
    super.initState();
    _loadProfileData();
    di.sl<HobbyProvider>().loadHobbies();
  }

  Future<void> _loadProfileData() async {
    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );

    // Load profile from API if not already loaded
    if (profileProvider.userProfile == null) {
      await profileProvider.loadProfile();
    }

    if (!mounted) return;

    final userProfile = profileProvider.userProfile;

    if (userProfile != null) {
      // Set name
      _firstNameController.text = userProfile.firstName;
      _lastNameController.text = userProfile.lastName;

      // Set DOB - format as DD/MM/YYYY
      _dobController.text = DateFormat('dd/MM/yyyy').format(userProfile.dob);

      // Set phone number
      _phoneController.text = userProfile.phoneNo;

      // Set bio
      _bioController.text = userProfile.bio ?? '';

      // Set email
      _emailController.text = userProfile.email ?? '';

      // Set address - use address field directly, fallback to addresses list
      if (userProfile.address != null && userProfile.address!.isNotEmpty) {
        _addressController.text = userProfile.address!;
      } else if (userProfile.addresses != null &&
          userProfile.addresses!.isNotEmpty) {
        // Extract address string from addresses list
        final address = userProfile.addresses!.first.toString();
        if (address.isNotEmpty && address != 'null') {
          _addressController.text = address;
        }
      }

      // Set person type
      _selectedPersonType = userProfile.personType;

      // Set visibility policies from API (when viewing own profile for edit)
      if (userProfile.bioPolicies != null) {
        _bioPolicy = policyToProfileVisibility(userProfile.bioPolicies);
      }
      if (userProfile.firstNamePolicies != null) {
        _firstNamePolicy = policyToProfileVisibility(
          userProfile.firstNamePolicies,
        );
      }
      if (userProfile.phoneNoPolicies != null) {
        _phoneNoPolicy = policyToProfileVisibility(userProfile.phoneNoPolicies);
      }
      if (userProfile.dobPolicies != null) {
        _dobPolicy = policyToProfileVisibility(userProfile.dobPolicies);
      }
      if (userProfile.emailPolicies != null) {
        _emailPolicy = policyToProfileVisibility(userProfile.emailPolicies);
      }
      if (userProfile.addressPolicies != null) {
        _addressPolicy = policyToProfileVisibility(userProfile.addressPolicies);
      }
      if (userProfile.hobbyPolicies != null) {
        _hobbyPolicy = policyToProfileVisibility(userProfile.hobbyPolicies);
      }
      if (userProfile.personTypePolicies != null) {
        _personTypePolicy = policyToProfileVisibility(
          userProfile.personTypePolicies,
        );
      }

      // Set hobbies
      if (userProfile.hobby != null && userProfile.hobby!.isNotEmpty) {
        _selectedHobbies = userProfile.hobby!
            .map((h) => h.toString())
            .where((h) => h.isNotEmpty)
            .toList();
      }
    }

    // Read the photo straight from the backend profile, not the resolved
    // display value (which can lag or reflect a different selected profile
    // page) — this is what keeps the picture in sync with the server.
    final fixedUrl = UrlUtil.fixDigitalOceanUrl(userProfile?.userImage);
    _profileImageUrl = fixedUrl.isNotEmpty ? fixedUrl : null;

    setState(() {
      _isLoading = false;
    });
  }

  DateTime? _parseDob() {
    final dobText = _dobController.text.trim();
    return dobText.isNotEmpty
        ? DateFormat('dd/MM/yyyy').tryParse(dobText)
        : null;
  }

  Future<void> _showPolicySheet(
    String fieldLabel,
    ValueChanged<ProfileFieldVisibility> onChanged,
    ProfileFieldVisibility initial,
  ) async {
    final result = await showProfileVisibilityBottomSheet(
      context,
      initialVisibility: initial,
    );
    if (result != null) onChanged(result);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _dobController.dispose();
    _bioController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _hobbySearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final title =
        localizations.translate('socialProfileEditTitle') ?? 'Edit Profile';

    return TransparentStatusBar(
      child: Scaffold(
        backgroundColor: const Color(0xFF000000),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _Header(title: title),
              Expanded(
                child: _isLoading
                    ? const Center(child: ThemedLoader())
                    : SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 16.h,
                        ),
                        child: Center(
                          child: Container(
                            width: 350.w,
                            padding: EdgeInsets.symmetric(horizontal: 10.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 16.h),
                                _ProfilePictureSection(
                                  imagePath: _profileImageUrl,
                                  profileImageUrl: _profileImageUrl,
                                  selectedImageFile: _selectedImageFile,
                                  onTap: _pickProfileImage,
                                ),
                                SizedBox(height: 24.h),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: _PlainFormField(
                                        label: 'First name',
                                        controller: _firstNameController,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: _PlainFormField(
                                        label: 'Last name',
                                        controller: _lastNameController,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 24.h),
                                _FormFieldWithPolicy(
                                  label: 'Date of birth',
                                  controller: _dobController,
                                  readOnly: true,
                                  hintText: 'Select your date of birth',
                                  onFieldTap: () =>
                                      context.push(AppRoutes.socialChangeDob),
                                  policyVisibility: _dobPolicy,
                                  onPolicyTap: () => _showPolicySheet(
                                    'Date of birth',
                                    (v) => setState(() => _dobPolicy = v),
                                    _dobPolicy,
                                  ),
                                ),
                                SizedBox(height: 24.h),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: AppPhoneField(
                                        label: 'Phone number',
                                        controller: _phoneController,
                                        height: 52.h,
                                        initialCountryCode:
                                            _selectedCountryCode,
                                        onCountryCodeChanged: (code) {
                                          setState(
                                            () => _selectedCountryCode = code,
                                          );
                                        },
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Padding(
                                      padding: EdgeInsets.only(top: 22.h),
                                      child: _VisibilityIconButton(
                                        visibility: _phoneNoPolicy,
                                        onTap: () => _showPolicySheet(
                                          'Phone number',
                                          (v) => setState(
                                            () => _phoneNoPolicy = v,
                                          ),
                                          _phoneNoPolicy,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 24.h),
                                _FormFieldWithPolicy(
                                  label: 'Email',
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  hintText: 'Enter your email address',
                                  policyVisibility: _emailPolicy,
                                  onPolicyTap: () => _showPolicySheet(
                                    'Email',
                                    (v) => setState(() => _emailPolicy = v),
                                    _emailPolicy,
                                  ),
                                ),
                                SizedBox(height: 24.h),
                                _BioFormFieldWithPolicy(
                                  label: 'Bio',
                                  controller: _bioController,
                                  maxLength: 80,
                                  hintText: 'Tell us a little about yourself',
                                  policyVisibility: _bioPolicy,
                                  onPolicyTap: () => _showPolicySheet(
                                    'Bio',
                                    (v) => setState(() => _bioPolicy = v),
                                    _bioPolicy,
                                  ),
                                ),
                                SizedBox(height: 24.h),
                                _FormFieldWithPolicy(
                                  label: 'Address',
                                  controller: _addressController,
                                  hintText: 'Enter your address',
                                  policyVisibility: _addressPolicy,
                                  onPolicyTap: () => _showPolicySheet(
                                    'Address',
                                    (v) => setState(() => _addressPolicy = v),
                                    _addressPolicy,
                                  ),
                                ),
                                SizedBox(height: 24.h),
                                _PersonTypeDropdownField(
                                  selectedValue: _selectedPersonType,
                                  options: _personTypeOptions,
                                  onChanged: (value) {
                                    setState(() => _selectedPersonType = value);
                                  },
                                  policyVisibility: _personTypePolicy,
                                  onPolicyTap: () => _showPolicySheet(
                                    'Person type',
                                    (v) =>
                                        setState(() => _personTypePolicy = v),
                                    _personTypePolicy,
                                  ),
                                ),
                                SizedBox(height: 24.h),
                                _HobbySectionWithPolicy(
                                  searchController: _hobbySearchController,
                                  selectedHobbies: _selectedHobbies,
                                  policyVisibility: _hobbyPolicy,
                                  onPolicyTap: () => _showPolicySheet(
                                    'Hobby',
                                    (v) => setState(() => _hobbyPolicy = v),
                                    _hobbyPolicy,
                                  ),
                                  onAddHobby: (hobby) {
                                    setState(() {
                                      if (!_selectedHobbies.contains(hobby)) {
                                        _selectedHobbies.add(hobby);
                                      }
                                      _hobbySearchController.clear();
                                    });
                                  },
                                  onRemoveHobby: (hobby) {
                                    setState(() {
                                      _selectedHobbies.remove(hobby);
                                    });
                                  },
                                ),
                                SizedBox(height: 24.h),
                                _SaveButton(
                                  isLoading: _isSaving,
                                  onTap: _isSaving
                                      ? null
                                      : () async {
                                          if (!mounted) return;

                                          // Validate before save
                                          final firstName = _firstNameController
                                              .text
                                              .trim();
                                          final lastName = _lastNameController
                                              .text
                                              .trim();
                                          if (firstName.isEmpty) {
                                            AppSnackbar.showError(
                                              'First name is required',
                                              context: context,
                                            );
                                            return;
                                          }
                                          final email = _emailController.text
                                              .trim();
                                          if (email.isNotEmpty) {
                                            final emailError =
                                                Validators.validateEmail(email);
                                            if (emailError != null) {
                                              AppSnackbar.showError(
                                                emailError,
                                                context: context,
                                              );
                                              return;
                                            }
                                          }

                                          final phone = _phoneController.text
                                              .replaceAll(' ', '')
                                              .replaceAll('-', '')
                                              .replaceAll('(', '')
                                              .replaceAll(')', '');
                                          if (phone.isNotEmpty) {
                                            final phoneError =
                                                Validators.validateOptionalPhone(
                                                  phone,
                                                );
                                            if (phoneError != null) {
                                              AppSnackbar.showError(
                                                phoneError,
                                                context: context,
                                              );
                                              return;
                                            }
                                          }

                                          setState(() {
                                            _isSaving = true;
                                          });

                                          final profileProvider =
                                              Provider.of<ProfileProvider>(
                                                context,
                                                listen: false,
                                              );
                                          final selectedImageFile =
                                              _selectedImageFile;

                                          try {
                                            var imageUrl = _profileImageUrl;
                                            if (selectedImageFile != null) {
                                              final uploadResult =
                                                  await _uploadFile(
                                                    selectedImageFile.path,
                                                  );
                                              final uploadedFile = uploadResult
                                                  .fold(
                                                    (failure) => null,
                                                    (file) => file,
                                                  );
                                              if (!context.mounted) return;
                                              if (uploadedFile == null) {
                                                setState(() {
                                                  _isSaving = false;
                                                });
                                                AppSnackbar.showError(
                                                  ToastMessages.uploadError,
                                                  context: context,
                                                );
                                                return;
                                              }
                                              imageUrl =
                                                  uploadedFile
                                                      .location
                                                      .isNotEmpty
                                                  ? uploadedFile.location
                                                  : uploadedFile.url;
                                              if (imageUrl.isEmpty) {
                                                setState(() {
                                                  _isSaving = false;
                                                });
                                                AppSnackbar.showError(
                                                  ToastMessages.uploadError,
                                                  context: context,
                                                );
                                                return;
                                              }
                                            }

                                            final dobToSend = _parseDob();
                                            final success = await profileProvider
                                                .updateProfile(
                                                  firstName: firstName,
                                                  lastName: lastName,
                                                  phoneNo: phone,
                                                  dob: dobToSend,
                                                  bio: _bioController.text
                                                      .trim(),
                                                  email: email,
                                                  address: _addressController
                                                      .text
                                                      .trim(),
                                                  hobbies: _selectedHobbies,
                                                  personType:
                                                      _selectedPersonType,
                                                  userImage: imageUrl,
                                                  firstNamePolicies:
                                                      profileVisibilityToPolicy(
                                                        _firstNamePolicy,
                                                      ),
                                                  lastNamePolicies:
                                                      profileVisibilityToPolicy(
                                                        _firstNamePolicy,
                                                      ),
                                                  phoneNoPolicies:
                                                      profileVisibilityToPolicy(
                                                        _phoneNoPolicy,
                                                      ),
                                                  dobPolicies:
                                                      profileVisibilityToPolicy(
                                                        _dobPolicy,
                                                      ),
                                                  emailPolicies:
                                                      profileVisibilityToPolicy(
                                                        _emailPolicy,
                                                      ),
                                                  addressPolicies:
                                                      profileVisibilityToPolicy(
                                                        _addressPolicy,
                                                      ),
                                                  hobbyPolicies:
                                                      profileVisibilityToPolicy(
                                                        _hobbyPolicy,
                                                      ),
                                                  bioPolicies:
                                                      profileVisibilityToPolicy(
                                                        _bioPolicy,
                                                      ),
                                                  personTypePolicies:
                                                      profileVisibilityToPolicy(
                                                        _personTypePolicy,
                                                      ),
                                                );

                                            if (!context.mounted) return;
                                            setState(() {
                                              _isSaving = false;
                                              if (success) {
                                                _profileImageUrl = imageUrl;
                                                _selectedImageFile = null;
                                              }
                                            });
                                            if (success) {
                                              AppSnackbar.showSuccess(
                                                ToastMessages.profileUpdated,
                                                context: context,
                                              );
                                              context.pop();
                                            } else {
                                              AppSnackbar.showError(
                                                profileProvider.errorMessage ??
                                                    ToastMessages.genericError,
                                                context: context,
                                              );
                                            }
                                          } catch (e) {
                                            if (!context.mounted) return;
                                            setState(() {
                                              _isSaving = false;
                                            });
                                            AppSnackbar.showError(
                                              ToastMessages.genericError,
                                              context: context,
                                            );
                                          }
                                        },
                                ),
                                SizedBox(height: 16.h),
                              ],
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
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
              _selectedImageFile = File(croppedFile.path);
              _profileImageUrl = null;
            });
          }
        }
      } catch (e) {
        if (mounted) {
          AppSnackbar.showError(ToastMessages.imageSelectError);
        }
      }
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 8.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: SizedBox(
            height: 32.w,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    onTap: () {
                      try {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go(AppRoutes.dashboard);
                        }
                      } catch (_) {
                        context.go(AppRoutes.dashboard);
                      }
                    },
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 20.w,
                    ),
                  ),
                ),
                Text(
                  title,
                  style: AppTypography.h5.copyWith(
                    fontSize: 18.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 16.h),
        Divider(height: 1.h, color: Colors.white.withValues(alpha: 0.1)),
      ],
    );
  }
}

class _ProfilePictureSection extends StatelessWidget {
  const _ProfilePictureSection({
    required this.imagePath,
    this.profileImageUrl,
    this.selectedImageFile,
    this.onTap,
  });

  final String? imagePath;
  final String? profileImageUrl;
  final File? selectedImageFile;
  final VoidCallback? onTap;

  bool get _isNetworkImage =>
      profileImageUrl != null &&
      (profileImageUrl!.startsWith('http://') ||
          profileImageUrl!.startsWith('https://'));

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 111.w,
            height: 111.w,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: selectedImageFile != null
                  ? Image.file(
                      selectedImageFile!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholderIcon();
                      },
                    )
                  : _isNetworkImage
                  ? Image.network(
                      profileImageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholderIcon();
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(child: ThemedLoader());
                      },
                    )
                  : imagePath != null && imagePath!.isNotEmpty
                  ? Image.asset(
                      imagePath!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholderIcon();
                      },
                    )
                  : _buildPlaceholderIcon(),
            ),
          ),
          Positioned(
            right: 0.w,
            left: 0.w,
            bottom: -10.h,
            child: GestureDetector(
              onTap: onTap,
              child: Container(
                width: 36.w,
                height: 36.w,
                decoration: const BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.camera_alt_outlined,
                  size: 18.w,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderIcon() {
    return Container(
      width: 111.w,
      height: 111.w,
      decoration: const BoxDecoration(
        color: Color(0xFF2A2A2A),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.person,
        size: 55.w,
        color: Colors.white.withValues(alpha: 0.6),
      ),
    );
  }
}

class _FormFieldWithPolicy extends StatelessWidget {
  const _FormFieldWithPolicy({
    required this.label,
    required this.controller,
    this.readOnly = false,
    this.keyboardType,
    this.onFieldTap,
    this.hintText,
    required this.policyVisibility,
    required this.onPolicyTap,
  });

  final String label;
  final TextEditingController controller;
  final bool readOnly;
  final TextInputType? keyboardType;
  final String? hintText;

  /// When set, taps anywhere on the field open this instead of editing
  /// inline (used for Date of birth, which has its own change flow).
  final VoidCallback? onFieldTap;
  final ProfileFieldVisibility policyVisibility;
  final VoidCallback onPolicyTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            fontSize: 13.sp,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 5.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: GestureDetector(
                onTap: onFieldTap,
                child: Container(
                  height: 52.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF101010),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    enabled: !readOnly,
                    controller: controller,
                    readOnly: readOnly,
                    keyboardType: keyboardType,
                    maxLines: 1,
                    textAlign: TextAlign.start,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 12.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      hintText: hintText,
                      hintStyle: AppTypography.bodyMedium.copyWith(
                        fontSize: 12.sp,
                        color: Colors.white.withValues(alpha: 0.4),
                        fontWeight: FontWeight.w500,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 12.h,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            _VisibilityIconButton(
              visibility: policyVisibility,
              onTap: onPolicyTap,
            ),
          ],
        ),
      ],
    );
  }
}

/// Plain labeled text field with no privacy/visibility control (used for
/// First name / Last name, which the design doesn't expose a policy for).
class _PlainFormField extends StatelessWidget {
  const _PlainFormField({required this.label, required this.controller});

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            fontSize: 13.sp,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 5.h),
        Container(
          height: 52.h,
          decoration: BoxDecoration(
            color: const Color(0xFF101010),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: TextField(
            controller: controller,
            maxLines: 1,
            textAlign: TextAlign.start,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 12.sp,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              contentPadding: EdgeInsets.symmetric(
                horizontal: 20.w,
                vertical: 12.h,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }
}

class _BioFormFieldWithPolicy extends StatelessWidget {
  const _BioFormFieldWithPolicy({
    required this.label,
    required this.controller,
    this.maxLength = 80,
    this.hintText,
    required this.policyVisibility,
    required this.onPolicyTap,
  });

  final String label;
  final TextEditingController controller;
  final int maxLength;
  final String? hintText;
  final ProfileFieldVisibility policyVisibility;
  final VoidCallback onPolicyTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            fontSize: 13.sp,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 5.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF101010),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: TextField(
                  controller: controller,
                  maxLines: 3,
                  maxLength: maxLength,
                  textAlign: TextAlign.start,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 12.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: AppTypography.bodyMedium.copyWith(
                      fontSize: 12.sp,
                      color: Colors.white.withValues(alpha: 0.4),
                      fontWeight: FontWeight.w500,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 12.h,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    counterStyle: AppTypography.bodySmall.copyWith(
                      fontSize: 11.sp,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            _VisibilityIconButton(
              visibility: policyVisibility,
              onTap: onPolicyTap,
            ),
          ],
        ),
      ],
    );
  }
}

/// Plain tap-to-reveal dropdown for a fixed list of Person Type options
/// (no search/filtering), with the same external privacy-icon treatment as
/// the other profile fields.
class _PersonTypeDropdownField extends StatefulWidget {
  const _PersonTypeDropdownField({
    required this.selectedValue,
    required this.options,
    required this.onChanged,
    required this.policyVisibility,
    required this.onPolicyTap,
  });

  final String? selectedValue;
  final List<String> options;
  final ValueChanged<String> onChanged;
  final ProfileFieldVisibility policyVisibility;
  final VoidCallback onPolicyTap;

  @override
  State<_PersonTypeDropdownField> createState() =>
      _PersonTypeDropdownFieldState();
}

class _PersonTypeDropdownFieldState extends State<_PersonTypeDropdownField> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Person type',
          style: AppTypography.bodySmall.copyWith(
            fontSize: 13.sp,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 5.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF101010),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _isOpen = !_isOpen),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 12.h,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.selectedValue ?? 'Select person type',
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 12.sp,
                                  color: widget.selectedValue != null
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.6),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Icon(
                              _isOpen
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              size: 20.w,
                              color: Colors.white.withValues(alpha: 0.6),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_isOpen) ...[
                      Divider(
                        height: 1.h,
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                      ...widget.options.map((option) {
                        return GestureDetector(
                          onTap: () {
                            widget.onChanged(option);
                            setState(() => _isOpen = false);
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 12.h,
                            ),
                            child: Text(
                              option,
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 12.sp,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),
            SizedBox(width: 12.w),
            _VisibilityIconButton(
              visibility: widget.policyVisibility,
              onTap: widget.onPolicyTap,
            ),
          ],
        ),
      ],
    );
  }
}

class _HobbySectionWithPolicy extends StatelessWidget {
  const _HobbySectionWithPolicy({
    required this.searchController,
    required this.selectedHobbies,
    required this.policyVisibility,
    required this.onPolicyTap,
    required this.onAddHobby,
    required this.onRemoveHobby,
  });

  final TextEditingController searchController;
  final List<String> selectedHobbies;
  final ProfileFieldVisibility policyVisibility;
  final VoidCallback onPolicyTap;
  final ValueChanged<String> onAddHobby;
  final ValueChanged<String> onRemoveHobby;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hobby',
          style: AppTypography.bodySmall.copyWith(
            fontSize: 12.sp,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 5.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _HobbySection(
                searchController: searchController,
                selectedHobbies: selectedHobbies,
                onAddHobby: onAddHobby,
                onRemoveHobby: onRemoveHobby,
              ),
            ),
            SizedBox(width: 12.w),
            _VisibilityIconButton(
              visibility: policyVisibility,
              onTap: onPolicyTap,
            ),
          ],
        ),
      ],
    );
  }
}

class _HobbySection extends StatelessWidget {
  const _HobbySection({
    required this.searchController,
    required this.selectedHobbies,
    required this.onAddHobby,
    required this.onRemoveHobby,
  });

  final TextEditingController searchController;
  final List<String> selectedHobbies;
  final ValueChanged<String> onAddHobby;
  final ValueChanged<String> onRemoveHobby;

  @override
  Widget build(BuildContext context) {
    final hobbyProvider = di.sl<HobbyProvider>();
    return Container(
      padding: EdgeInsets.all(12.h),
      decoration: BoxDecoration(
        color: const Color(0xFF101010),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Hobby',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 13.sp,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            height: 52.h,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(100.r),
            ),
            padding: EdgeInsets.symmetric(horizontal: 23.w),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchController,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 14.sp,
                      color: Colors.white,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search Hobby',
                      hintStyle: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        color: const Color(0xFF696969),
                        fontWeight: FontWeight.w600,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                    ),
                  ),
                ),
                Icon(Icons.search, size: 24.w, color: const Color(0xFF696969)),
              ],
            ),
          ),
          ListenableBuilder(
            listenable: Listenable.merge([searchController, hobbyProvider]),
            builder: (context, _) {
              final query = searchController.text.trim();
              final suggestions = hobbyProvider
                  .getHobbiesMatching(query)
                  .where((h) => !selectedHobbies.contains(h.name))
                  .take(8)
                  .toList();
              if (suggestions.isEmpty) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: EdgeInsets.only(top: 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: suggestions
                      .map(
                        (h) => InkWell(
                          onTap: () => onAddHobby(h.name),
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.h),
                            child: Text(
                              h.name,
                              style: AppTypography.bodyMedium.copyWith(
                                color: Colors.white70,
                                fontSize: 14.sp,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              );
            },
          ),
          if (selectedHobbies.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: selectedHobbies.map((hobby) {
                return _HobbyChip(
                  label: hobby,
                  onRemove: () => onRemoveHobby(hobby),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _HobbyChip extends StatelessWidget {
  const _HobbyChip({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              color: Colors.white,
            ),
          ),
          SizedBox(width: 6.w),
          GestureDetector(
            onTap: onRemove,
            child: Icon(Icons.close, size: 18.w, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.onTap, this.isLoading = false});

  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 52.h,
        decoration: BoxDecoration(
          gradient: onTap != null
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF299FF1),
                    Color(0xFFB33BC2),
                    Color(0xFFF9246B),
                  ],
                )
              : null,
          color: onTap != null ? null : Colors.white.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12.r),
        ),
        alignment: Alignment.center,
        child: isLoading
            ? SizedBox(
                width: 24.w,
                height: 24.w,
                child: const ThemedLoader(useLightColor: true, strokeWidth: 2),
              )
            : Text(
                'Save Details',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.96,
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
          // Camera and Gallery options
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
                        SizedBox(height: 12.h),
                        Text(
                          'Camera',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 14.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 60.w),
                  // Gallery option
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
                            'assets/icons/social/solar_gallery_bold.png',
                            width: 56.w,
                            height: 56.w,
                            color: Colors.white,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.photo_library,
                                size: 56.w,
                                color: Colors.white,
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          'Gallery',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 14.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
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
