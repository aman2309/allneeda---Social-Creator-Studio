import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Storage service for managing recent search keywords
class SearchKeywordsStorage {
  SearchKeywordsStorage._();

  static const String _recentKeywordsKey = 'recent_search_keywords';
  static const int _maxKeywords = 10;

  /// Get recent search keywords
  static Future<List<String>> getRecentKeywords() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keywordsJson = prefs.getString(_recentKeywordsKey);
      if (keywordsJson != null) {
        final List<dynamic> decoded = json.decode(keywordsJson);
        return decoded.map((e) => e.toString()).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Add a new search keyword to recent keywords
  static Future<void> addKeyword(String keyword) async {
    if (keyword.trim().isEmpty) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final keywords = await getRecentKeywords();

      // Remove if already exists (to move it to the front)
      keywords.remove(keyword.trim());

      // Add to the front
      keywords.insert(0, keyword.trim());

      // Keep only the most recent keywords
      if (keywords.length > _maxKeywords) {
        keywords.removeRange(_maxKeywords, keywords.length);
      }

      // Save to SharedPreferences
      await prefs.setString(_recentKeywordsKey, json.encode(keywords));
    } catch (e) {
      // Handle error silently
    }
  }

  /// Clear all recent keywords
  static Future<void> clearKeywords() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_recentKeywordsKey);
    } catch (e) {
      // Handle error silently
    }
  }

  /// Remove a specific keyword
  static Future<void> removeKeyword(String keyword) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keywords = await getRecentKeywords();
      keywords.remove(keyword);
      await prefs.setString(_recentKeywordsKey, json.encode(keywords));
    } catch (e) {
      // Handle error silently
    }
  }
}
