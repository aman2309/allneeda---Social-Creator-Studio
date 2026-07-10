import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

/// Token storage service for managing authentication tokens
class TokenStorage {
  TokenStorage._();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  /// Save access token
  static Future<void> saveAccessToken(String token) async {
    await _storage.write(key: AppConstants.tokenKey, value: token);
  }

  /// Get access token
  static Future<String?> getAccessToken() async {
    return await _storage.read(key: AppConstants.tokenKey);
  }

  /// Save refresh token
  static Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: AppConstants.refreshTokenKey, value: token);
  }

  /// Get refresh token
  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: AppConstants.refreshTokenKey);
  }

  /// Save user ID
  static Future<void> saveUserId(String userId) async {
    await _storage.write(key: AppConstants.userIdKey, value: userId);
  }
  static Future<void> saveMongoUserId(String mongoId) async {
    await _storage.write(
      key: AppConstants.mongoUserIdKey,
      value: mongoId,
    );
  }
  static Future<String?> getMongoUserId() async {
    return await _storage.read(
      key: AppConstants.mongoUserIdKey,
    );
  }
  /// Get user ID
  static Future<String?> getUserId() async {
    return await _storage.read(key: AppConstants.userIdKey);
  }

  /// Save first name
  static Future<void> saveFirstName(String firstName) async {
    await _storage.write(
      key: AppConstants.firstNameKey,
      value: firstName,
    );
  }

  /// Get first name
  static Future<String?> getFirstName() async {
    return await _storage.read(
      key: AppConstants.firstNameKey,
    );
  }

  /// Save last name
  static Future<void> saveLastName(String lastName) async {
    await _storage.write(
      key: AppConstants.lastNameKey,
      value: lastName,
    );
  }

  /// Get last name
  static Future<String?> getLastName() async {
    return await _storage.read(
      key: AppConstants.lastNameKey,
    );
  }

  /// Save profile image
  static Future<void> saveProfileImage(String profileImage) async {
    await _storage.write(
      key: AppConstants.profileImageKey,
      value: profileImage,
    );
  }

  /// Get profile image
  static Future<String?> getProfileImage() async {
    return await _storage.read(
      key: AppConstants.profileImageKey,
    );
  }

  /// Clear all tokens and any other data in secure storage
  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  /// Check if user is authenticated
  static Future<bool> isAuthenticated() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}

