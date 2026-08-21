import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:ip_country_lookup/ip_country_lookup.dart';
import 'package:mr_amani_customer_app/core/services/permission_helper.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/delete_user.dart';

import 'package:mr_amani_customer_app/core/utils/profile_content_cache.dart';
import 'package:mr_amani_customer_app/core/utils/profile_storage.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/features/social_profile/domain/entities/social_profile.dart';
import 'package:mr_amani_customer_app/features/social_profile/domain/usecases/get_all_social_profile_pages.dart';
import 'package:mr_amani_customer_app/features/user_profile/domain/entities/user_profile.dart';
import 'package:mr_amani_customer_app/features/user_profile/domain/usecases/get_user_profile_by_auth.dart';
import 'package:mr_amani_customer_app/features/user_profile/domain/usecases/get_user_qr_code_image.dart';
import 'package:mr_amani_customer_app/features/user_profile/domain/usecases/update_user_profile.dart';

/// Provider for managing selected profile state
class ProfileProvider extends ChangeNotifier {
  ProfileProvider(
    this._getUserProfileByAuth,
    this._updateUserProfile,
    this._getUserQrCodeImage,
    this._deleteUser,
    this._getAllSocialProfilePages,
  ) {
    _initialize();
  }

  final GetUserProfileByAuth _getUserProfileByAuth;
  final UpdateUserProfile _updateUserProfile;
  final GetUserQrCodeImage _getUserQrCodeImage;

  final DeleteUser _deleteUser;
  final GetAllSocialProfilePages _getAllSocialProfilePages;

  // Profile state
  String _profileName = '';
  String _profileImagePath = '';
  bool _isLoading = false;
  UserProfile? _userProfile;
  String? _errorMessage;

  // Cache management - prevent unnecessary API calls
  DateTime? _lastProfileFetchTime;
  static const Duration _cacheValidDuration = Duration(minutes: 5);

  // Guard: only attempt country update once per session
  bool _hasAttemptedCountryUpdate = false;

  // QR code state
  String? _qrCodeImageBase64;
  bool _isLoadingQrCode = false;
  String? _qrCodeError;

  Uint8List? _qrImageBytes;
  Uint8List? get qrImageBytes => _qrImageBytes;

  /// Profile pages (personal + professional) from `ProfilePage/getAll`.
  List<ProfilePageItem> _profilePages = [];
  int? _selectedProfilePageId;
  bool _isLoadingProfilePages = false;

  /// Bumped on logout and new login so profile UI can drop stale content.
  int _profileSessionGeneration = 0;
  int get profileSessionGeneration => _profileSessionGeneration;

  /// Pending DOB for verification flow (Change DOB -> capture image -> update API).
  /// Set when user selects new DOB and taps Next; cleared after successful update.
  DateTime? _pendingDobForVerification;
  DateTime? get pendingDobForVerification => _pendingDobForVerification;
  void setPendingDobForVerification(DateTime? dob) {
    _pendingDobForVerification = dob;
    notifyListeners();
  }

  // Getters
  String get profileName => _profileName;
  String get profileImagePath => _profileImagePath;
  bool get isLoading => _isLoading;
  UserProfile? get userProfile => _userProfile;
  String? get errorMessage => _errorMessage;
  String? get qrCodeImageBase64 => _qrCodeImageBase64;
  bool get isLoadingQrCode => _isLoadingQrCode;
  String? get qrCodeError => _qrCodeError;

  List<ProfilePageItem> get profilePages => List.unmodifiable(_profilePages);
  int? get selectedProfilePageId => _selectedProfilePageId;
  bool get isLoadingProfilePages => _isLoadingProfilePages;

  /// Initialize and load profile from storage and API
  Future<void> _initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      _selectedProfilePageId = await ProfileStorage.getSelectedProfilePageId();

      // First try to load from API
      await fetchUserProfileFromAPI();

      // If profile loaded, attempt to update country from IP lookup (once per session)
      if (_userProfile != null && !_hasAttemptedCountryUpdate) {
        unawaited(updateCountryFromIpLookup());
      }

      // If API fails, fallback to storage
      if (_userProfile == null) {
        final selectedName = await ProfileStorage.getSelectedProfileName();
        final selectedImagePath =
            await ProfileStorage.getSelectedProfileImagePath();

        _profileName = selectedName;
        _profileImagePath = selectedImagePath;
      }
    } catch (e) {
      // If loading fails, keep empty values
      // Profile will remain empty until API succeeds
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Loads personal + professional profile pages for the current user.
  Future<void> loadProfilePages() async {
    final userIdString = await TokenStorage.getUserId();
    final userId = int.tryParse(userIdString ?? '');
    if (userId == null) {
      return;
    }

    _isLoadingProfilePages = true;
    notifyListeners();

    final result = await _getAllSocialProfilePages(
      GetAllSocialProfilePagesParams(userId: userId),
    );

    result.fold((_) {}, (data) {
      _profilePages = data.items;
    });

    _isLoadingProfilePages = false;
    _applyResolvedDisplay();
    notifyListeners();
  }

  void _applyResolvedDisplay() {
    final id = _selectedProfilePageId;
    if (id != null && _profilePages.isNotEmpty) {
      ProfilePageItem? match;
      for (final p in _profilePages) {
        if (p.profilePageId == id) {
          match = p;
          break;
        }
      }
      if (match != null) {
        _profileName = match.name;
        _profileImagePath = match.profileImage ?? '';
        return;
      }
    }

    if (_userProfile != null) {
      final firstName = _userProfile!.firstName.trim();
      final lastName = _userProfile!.lastName.trim();
      _profileName = '$firstName $lastName'.trim();
      _profileImagePath =
          _userProfile!.userImage != null && _userProfile!.userImage!.isNotEmpty
          ? _userProfile!.userImage!
          : '';
    }
  }

  /// Check if profile cache is still valid
  bool get _isProfileCacheValid {
    if (_userProfile == null || _lastProfileFetchTime == null) {
      return false;
    }
    final now = DateTime.now();
    final cacheAge = now.difference(_lastProfileFetchTime!);
    return cacheAge < _cacheValidDuration;
  }

  // Future<void> deleteUser(int userId) async {
  //   try {
  //     await _userProfileRemoteDataSource.deleteUser(userId);
  //   } catch (e) {
  //     rethrow;
  //   }
  // }
  Future<void> deleteUser(String userId) async {
    try {
      await _deleteUser(userId);
    } catch (e) {
      rethrow;
    }
  }

  /// Fetch user profile from API
  /// [forceRefresh] - if true, bypasses cache and forces API call
  Future<void> fetchUserProfileFromAPI({bool forceRefresh = false}) async {
    // Skip user profile API if cache is valid, but still refresh profile pages list.
    if (!forceRefresh && _isProfileCacheValid) {
      await loadProfilePages();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _getUserProfileByAuth();

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
      },
      (response) {
        if (response.data != null) {
          _userProfile = response.data;
          // Update cache timestamp
          _lastProfileFetchTime = DateTime.now();
        }
        _isLoading = false;
        notifyListeners();
      },
    );

    if (_userProfile != null) {
      await loadProfilePages();
    } else {
      _applyResolvedDisplay();
      notifyListeners();
    }
  }

  /// Load profile from storage and API
  /// [forceRefresh] - if true, bypasses cache and forces API call
  Future<void> loadProfile({bool forceRefresh = false}) async {
    if (forceRefresh || !_isProfileCacheValid) {
      await fetchUserProfileFromAPI(forceRefresh: forceRefresh);
    }

    // Only use persisted selection when not forcing a fresh session fetch.
    if (_userProfile == null && !forceRefresh) {
      try {
        final selectedName = await ProfileStorage.getSelectedProfileName();
        final selectedImagePath =
            await ProfileStorage.getSelectedProfileImagePath();

        if (selectedName.isNotEmpty) {
          _profileName = selectedName;
        }
        if (selectedImagePath.isNotEmpty) {
          _profileImagePath = selectedImagePath;
        }
        notifyListeners();
      } catch (e) {
        // If loading fails, keep current values
      }
    }
  }

  /// Clears stale profile UI immediately after a new user signs in.
  void beginNewUserSession() {
    _profileSessionGeneration++;
    ProfileContentCache.clear();
    _profileName = '';
    _profileImagePath = '';
    _userProfile = null;
    _lastProfileFetchTime = null;
    _hasAttemptedCountryUpdate = false;
    _qrCodeImageBase64 = null;
    _errorMessage = null;
    _profilePages = [];
    _selectedProfilePageId = null;
    _isLoading = true;
    notifyListeners();
  }

  /// Loads profile for the current signed-in user (always from API).
  Future<void> loadProfileForNewSession() async {
    await loadProfile(forceRefresh: true);
  }

  /// Update user profile using API
  /// Policy values: 'Everyone', 'Friends', 'Only Me'
  /// [dob] - when provided, updates date of birth (e.g. from Change DOB flow after image capture).
  Future<bool> updateProfile({
    String? firstName,
    String? lastName,
    String? phoneNo,
    DateTime? dob,
    String? bio,
    String? email,
    String? address,
    List<String>? hobbies,
    String? personType,
    String? userImage,
    String? country,
    String? firstNamePolicies,
    String? lastNamePolicies,
    String? phoneNoPolicies,
    String? dobPolicies,
    String? emailPolicies,
    String? addressPolicies,
    String? hobbyPolicies,
    String? bioPolicies,
    String? personTypePolicies,
  }) async {
    if (_userProfile == null) {
      return false;
    }

    final profile = _userProfile!;

    final params = UpdateUserProfileParams(
      userId: profile.userId,
      firstName: firstName ?? profile.firstName,
      lastName: lastName ?? profile.lastName,
      phoneNo: phoneNo ?? profile.phoneNo,
      dob: dob ?? profile.dob,
      isAgreeTermsConditions: profile.isAgreeTermsConditions,
      roleId: profile.roleId.roleId,
      status: profile.status,
      isLoginPermissions: profile.isLoginPermissions,
      permissionsDeviceLocation: profile.permissionsDeviceLocation,
      freeTrialPlan: profile.freeTrialPlan,
      registrationType: profile.registrationType,
      bio: bio,
      email: email,
      address: address,
      hobby: hobbies,
      personType: personType,
      userImage: userImage,
      country: country,
      firstNamePolicies: firstNamePolicies,
      lastNamePolicies: lastNamePolicies,
      phoneNoPolicies: phoneNoPolicies,
      dobPolicies: dobPolicies,
      emailPolicies: emailPolicies,
      addressPolicies: addressPolicies,
      hobbyPolicies: hobbyPolicies,
      bioPolicies: bioPolicies,
      personTypePolicies: personTypePolicies,
    );

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _updateUserProfile(params);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (response) {
        if (response.data != null) {
          _userProfile = response.data;
          _lastProfileFetchTime = DateTime.now();
          if (_selectedProfilePageId != null) {
            _applyResolvedDisplay();
          } else {
            final firstName = response.data!.firstName.trim();
            final lastName = response.data!.lastName.trim();
            _profileName = '$firstName $lastName'.trim();
            final responseImage = response.data!.userImage;
            if (responseImage != null && responseImage.isNotEmpty) {
              _profileImagePath = responseImage;
            } else if (userImage != null && userImage.isNotEmpty) {
              _profileImagePath = userImage;
            } else if (userImage != null && userImage.isEmpty) {
              _profileImagePath = '';
            }
          }
        }
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  /// Update user country from IP lookup.
  /// Called when user enters the app. Runs once per session.
  /// Silently fails on IP lookup or API errors.
  Future<void> updateCountryFromIpLookup() async {
    if (_hasAttemptedCountryUpdate || _userProfile == null) return;
    _hasAttemptedCountryUpdate = true;

    try {
      final hasLocation = await PermissionHelper.instance
          .isLocationPermissionAllowed();
      if (!hasLocation) return;

      final countryData = await IpCountryLookup().getIpLocationData();
      final countryName = countryData.country_name;
      if (countryName == null || countryName.isEmpty) return;

      await updateProfile(country: countryName);
    } catch (_) {
      // Silently ignore - IP lookup or API may fail
    }
  }

  /// Load QR code image for the authenticated user
  ///
  /// This will fetch the latest profile (if needed) and then call the
  /// dedicated use case to get the Base64-encoded PNG image.
  Future<void> loadQrCodeImage() async {
    // Ensure we have a user profile to extract userId
    if (_userProfile == null) {
      await loadProfile();
    }

    if (_userProfile == null) {
      return;
    }

    _isLoadingQrCode = true;
    _qrCodeError = null;
    notifyListeners();

    final result = await _getUserQrCodeImage(_userProfile!.userId);

    result.fold(
      (failure) {
        _qrCodeError = failure.message;
        _isLoadingQrCode = false;
        notifyListeners();
      },

      // (qrBase64) {
      //   _qrCodeImageBase64 = qrBase64;
      //   _isLoadingQrCode = false;
      //   notifyListeners();
      // },
      //       (qrBase64) {
      //     // 🔥 prefix remove
      //     if (qrBase64.contains(',')) {
      //       _qrCodeImageBase64 = qrBase64.split(',').last;
      //     } else {
      //       _qrCodeImageBase64 = qrBase64;
      //     }
      //
      //     debugPrint("✅ FINAL QR BASE64: $_qrCodeImageBase64");
      //
      //     _isLoadingQrCode = false;
      //     notifyListeners();
      //   }
      //       (qrBytes) {
      //     _qrCodeImageBase64 = null; // clear old
      //
      //     // ✅ store bytes directly (IMPORTANT)
      //     _qrImageBytes = qrBytes;
      //
      //     debugPrint("✅ QR BYTES RECEIVED: ${qrBytes.length}");
      //
      //     _isLoadingQrCode = false;
      //     notifyListeners();
      //   }
      (qrBytes) {
        _qrCodeImageBase64 = null;

        _qrImageBytes = qrBytes; // ✅ अब error नहीं आएगा

        debugPrint("✅ QR BYTES RECEIVED: ${qrBytes.length}");

        _isLoadingQrCode = false;
        notifyListeners();
      },
    );
  }

  /// Set selected profile
  Future<void> setSelectedProfile({
    required String name,
    required String imagePath,
    int? profilePageId,
  }) async {
    try {
      await ProfileStorage.setSelectedProfile(name: name, imagePath: imagePath);
      await ProfileStorage.setSelectedProfilePageId(profilePageId);

      _selectedProfilePageId = profilePageId;
      _profileName = name;
      _profileImagePath = imagePath;
      notifyListeners();
    } catch (e) {
      // Handle error silently or rethrow based on requirements
      rethrow;
    }
  }

  /// Get available profiles list
  List<ProfileData> getAvailableProfiles() {
    if (_profilePages.isEmpty) {
      return [];
    }
    return _profilePages
        .map(
          (p) => ProfileData(
            name: p.name,
            avatarPath: p.profileImage ?? '',
            profilePageId: p.profilePageId,
            pageType: p.pageType,
          ),
        )
        .toList();
  }

  /// Check if a profile is currently selected
  bool isProfileSelected(String profileName, {int? profilePageId}) {
    if (profilePageId != null && _selectedProfilePageId != null) {
      return profilePageId == _selectedProfilePageId;
    }
    if (profilePageId != null || _selectedProfilePageId != null) {
      return false;
    }
    return _profileName == profileName;
  }

  /// Invalidate profile cache - forces next loadProfile() to fetch from API
  void invalidateProfileCache() {
    _lastProfileFetchTime = null;
  }

  /// Clear all profile data. Call on logout so next user gets fresh data.
  void clearCacheOnLogout() {
    _profileSessionGeneration++;
    ProfileContentCache.clear();
    _profileName = '';
    _profileImagePath = '';
    _userProfile = null;
    _lastProfileFetchTime = null;
    _hasAttemptedCountryUpdate = false;
    _qrCodeImageBase64 = null;
    _errorMessage = null;
    _profilePages = [];
    _selectedProfilePageId = null;
    _isLoading = false;
    notifyListeners();
    unawaited(ProfileStorage.clearSelectedProfile());
  }
}

/// Data class for profile information
class ProfileData {
  const ProfileData({
    required this.name,
    required this.avatarPath,
    this.profilePageId,
    this.pageType,
  });

  final String name;
  final String avatarPath;
  final int? profilePageId;
  final String? pageType;
}
