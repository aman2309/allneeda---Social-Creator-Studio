import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider for the app's language and translation preferences.
///
/// Only `en`/`ar` are real supported app locales today, so [appLocale] falls
/// back to `en` for any other picked display language — the pick itself is
/// still saved. The translate-posts preferences have no backing feature yet
/// (no content-translation is actually performed anywhere); they're stored
/// so the UI has somewhere real to persist to once that feature exists.
class LocaleProvider extends ChangeNotifier {
  static const _appLanguageCodeKey = 'locale_app_language_code';
  static const _alwaysTranslatePostsKey = 'locale_always_translate_posts';
  static const _translateIntoCodeKey = 'locale_translate_into_code';
  static const _doNotTranslateCodesKey = 'locale_do_not_translate_codes';
  static const _supportedLocaleCodes = {'en', 'ar'};

  String _appLanguageCode = 'en-US';
  bool _alwaysTranslatePosts = true;
  String _translateIntoCode = 'en';
  Set<String> _doNotTranslateCodes = {};

  LocaleProvider() {
    _load();
  }

  String get appLanguageCode => _appLanguageCode;
  bool get alwaysTranslatePosts => _alwaysTranslatePosts;
  String get translateIntoCode => _translateIntoCode;
  Set<String> get doNotTranslateCodes => _doNotTranslateCodes;

  Locale get appLocale {
    final bareCode = _appLanguageCode.split('-').first;
    return Locale(_supportedLocaleCodes.contains(bareCode) ? bareCode : 'en');
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _appLanguageCode =
          prefs.getString(_appLanguageCodeKey) ?? _appLanguageCode;
      _alwaysTranslatePosts =
          prefs.getBool(_alwaysTranslatePostsKey) ?? _alwaysTranslatePosts;
      _translateIntoCode =
          prefs.getString(_translateIntoCodeKey) ?? _translateIntoCode;
      _doNotTranslateCodes =
          prefs.getStringList(_doNotTranslateCodesKey)?.toSet() ?? {};
      notifyListeners();
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> setAppLanguageCode(String code) async {
    if (_appLanguageCode == code) return;
    _appLanguageCode = code;
    notifyListeners();
    await _save(_appLanguageCodeKey, code);
  }

  Future<void> setAlwaysTranslatePosts(bool value) async {
    if (_alwaysTranslatePosts == value) return;
    _alwaysTranslatePosts = value;
    notifyListeners();
    await _save(_alwaysTranslatePostsKey, value);
  }

  Future<void> setTranslateIntoCode(String code) async {
    if (_translateIntoCode == code) return;
    _translateIntoCode = code;
    notifyListeners();
    await _save(_translateIntoCodeKey, code);
  }

  Future<void> setDoNotTranslateCodes(Set<String> codes) async {
    _doNotTranslateCodes = codes;
    notifyListeners();
    await _save(_doNotTranslateCodesKey, codes.toList());
  }

  Future<void> _save(String key, Object value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (value is String) {
        await prefs.setString(key, value);
      } else if (value is bool) {
        await prefs.setBool(key, value);
      } else if (value is List<String>) {
        await prefs.setStringList(key, value);
      }
    } catch (e) {
      // Handle error silently
    }
  }
}
