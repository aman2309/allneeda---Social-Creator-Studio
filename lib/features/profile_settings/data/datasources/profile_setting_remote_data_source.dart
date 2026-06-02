import '../models/profile_setting_model.dart';

/// Remote data source interface for profile settings
abstract class ProfileSettingRemoteDataSource {
  Future<ProfileSettingModel> getProfileSettingByAuth();
  Future<ProfileSettingModel> createProfileSetting(
    ProfileSettingModel profileSetting,
  );
  Future<ProfileSettingModel> updateProfileSetting(
    int userId,
    ProfileSettingModel profileSetting,
  );
}

