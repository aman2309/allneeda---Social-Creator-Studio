import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/token_storage.dart';
import '../../domain/entities/profile_setting.dart';
import '../../domain/entities/notification_setting.dart';
import '../../domain/usecases/create_profile_setting.dart';
import '../../domain/usecases/update_profile_setting.dart';
import '../../domain/usecases/get_profile_setting_by_auth.dart';

/// Provider for profile settings
class ProfileSettingsProvider extends ChangeNotifier {
  ProfileSettingsProvider(
    this._getProfileSettingByAuth,
    this._createProfileSetting,
    this._updateProfileSetting,
  );

  final GetProfileSettingByAuth _getProfileSettingByAuth;
  final CreateProfileSetting _createProfileSetting;
  final UpdateProfileSetting _updateProfileSetting;

  bool _isLoading = false;
  Failure? _error;
  ProfileSetting? _profileSetting;

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  ProfileSetting? get profileSetting => _profileSetting;

  Future<void> loadProfileSettings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getProfileSettingByAuth();

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (setting) {
        _profileSetting = setting;
        _isLoading = false;
      },
    );

    notifyListeners();
  }

  Future<void> createProfileSetting({
    required int userId,
    required bool smsAlerts,
    required String appTheme,
    required bool termsCondition,
    required bool privacyPolicy,
    required List<NotificationSetting> notifications,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final profileSetting = ProfileSetting(
      userId: userId,
      smsAlerts: smsAlerts,
      appTheme: appTheme,
      termsCondition: termsCondition,
      privacyPolicy: privacyPolicy,
      notifications: notifications,
    );

    final result = await _createProfileSetting(profileSetting);

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (setting) {
        _profileSetting = setting;
        _isLoading = false;
      },
    );

    notifyListeners();
  }

  Future<void> updateProfileSetting({
    required int userId,
    required bool smsAlerts,
    required String appTheme,
    required bool termsCondition,
    required bool privacyPolicy,
    required List<NotificationSetting> notifications,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final profileSetting = ProfileSetting(
      userId: userId,
      smsAlerts: smsAlerts,
      appTheme: appTheme,
      termsCondition: termsCondition,
      privacyPolicy: privacyPolicy,
      notifications: notifications,
    );

    final result = await _updateProfileSetting(userId, profileSetting);

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (setting) {
        _profileSetting = setting;
        _isLoading = false;
      },
    );

    notifyListeners();
  }

  Future<int?> _getUserId() async {
    final userIdString = await TokenStorage.getUserId();
    if (userIdString != null && userIdString.isNotEmpty) {
      return int.tryParse(userIdString);
    }
    return null;
  }

  Future<void> saveSettings({
    required bool smsAlerts,
    required String appTheme,
    required bool termsCondition,
    required bool privacyPolicy,
    required List<NotificationSetting> notifications,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final userId = await _getUserId();
    if (userId == null) {
      _error = const UnknownFailure(message: 'User ID not found');
      _isLoading = false;
      notifyListeners();
      return;
    }

    // Use existing values if available, otherwise use provided values
    final currentSetting = _profileSetting;
    final finalSmsAlerts = currentSetting?.smsAlerts ?? smsAlerts;
    final finalAppTheme = currentSetting?.appTheme ?? appTheme;
    final finalTermsCondition =
        currentSetting?.termsCondition ?? termsCondition;
    final finalPrivacyPolicy = currentSetting?.privacyPolicy ?? privacyPolicy;

    // Always try to update first (even if _profileSetting is null, the setting might exist on server)
    // If update fails with 404, then create new
    final profileSetting = ProfileSetting(
      id: currentSetting?.id,
      userId: userId,
      smsAlerts: finalSmsAlerts,
      appTheme: finalAppTheme,
      termsCondition: finalTermsCondition,
      privacyPolicy: finalPrivacyPolicy,
      notifications: notifications,
    );

    final updateResult = await _updateProfileSetting(userId, profileSetting);

    updateResult.fold(
      (failure) {
        // If update fails with 404 (not found), try to create
        if (failure is ServerFailure && failure.statusCode == 404) {
          // Profile setting doesn't exist, create it
          createProfileSetting(
            userId: userId,
            smsAlerts: finalSmsAlerts,
            appTheme: finalAppTheme,
            termsCondition: finalTermsCondition,
            privacyPolicy: finalPrivacyPolicy,
            notifications: notifications,
          );
        } else {
          // Other error, set it
          _error = failure;
          _isLoading = false;
          notifyListeners();
        }
      },
      (setting) {
        // Update successful
        _profileSetting = setting;
        _isLoading = false;
        notifyListeners();
      },
    );
  }
}
