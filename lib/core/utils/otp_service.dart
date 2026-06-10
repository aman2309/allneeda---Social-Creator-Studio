import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

/// OTP service utility functions for device info and debug OTP management
/// Note: API calls are now handled through auth feature use cases
class OtpService {
  OtpService._();

  static const String _debugOtpKey = 'debug_otp';
  static const String _deviceIdKey = 'device_id';

  /// Get or create device ID
  static Future<String> getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    String? deviceId = prefs.getString(_deviceIdKey);
    
    if (deviceId == null) {
      // Generate a simple device ID (in production, use device_info_plus)
      deviceId = 'device_${DateTime.now().millisecondsSinceEpoch}';
      await prefs.setString(_deviceIdKey, deviceId);
    }
    
    return deviceId;
  }

  /// Get platform name
  static String getPlatform() {
    if (Platform.isAndroid) {
      return 'android';
    } else if (Platform.isIOS) {
      return 'ios';
    } else if (Platform.isWindows) {
      return 'windows';
    } else if (Platform.isMacOS) {
      return 'macos';
    } else if (Platform.isLinux) {
      return 'linux';
    }
    return 'unknown';
  }

  /// Get app version (in production, use package_info_plus)
  static String getAppVersion() {
    return '1.2.0';
  }

  /// Save OTP in debug mode
  static Future<void> saveDebugOtp(String otp) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_debugOtpKey, otp);
  }

  /// Get saved debug OTP
  static Future<String?> getDebugOtp() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_debugOtpKey);
  }

  /// Clear saved debug OTP
  static Future<void> clearDebugOtp() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_debugOtpKey);
  }
}

