import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/story_model.dart';
import '../../domain/repositories/social_reel_repository.dart';

/// Provider for stories
class StoryProvider extends ChangeNotifier {
  StoryProvider(this._repository) {
    _loadCachedStories();
  }

  final SocialReelRepository _repository;

  bool _isLoading = false;
  Failure? _error;
  List<StoryModel> _stories = [];
  List<StoryModel> _myStories = [];

  static const String _storiesCacheKey = 'social_stories_cache_v1';
  static const String _myStoriesCacheKey = 'social_my_stories_cache_v1';

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  List<StoryModel> get stories => _stories;
  List<StoryModel> get myStories => _myStories;

  Future<void> _loadCachedStories() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final storiesJson = prefs.getString(_storiesCacheKey);
      if (storiesJson != null && storiesJson.isNotEmpty) {
        final List<dynamic> decoded = json.decode(storiesJson) as List<dynamic>;
        _stories = decoded
            .map(
              (e) => StoryModel.fromJson(e as Map<String, dynamic>),
            )
            .toList();
      }

      final myStoriesJson = prefs.getString(_myStoriesCacheKey);
      if (myStoriesJson != null && myStoriesJson.isNotEmpty) {
        final List<dynamic> decoded =
            json.decode(myStoriesJson) as List<dynamic>;
        _myStories = decoded
            .map(
              (e) => StoryModel.fromJson(e as Map<String, dynamic>),
            )
            .toList();
      }

      if (_stories.isNotEmpty || _myStories.isNotEmpty) {
        notifyListeners();
      }
    } catch (e) {
      debugPrint('StoryProvider._loadCachedStories error: $e');
    }
  }

  Future<void> _cacheStories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Limit cache size to avoid storing too many items
      final toCache = _stories.take(20).toList();
      final encoded =
          json.encode(toCache.map((story) => story.toJson()).toList());
      await prefs.setString(_storiesCacheKey, encoded);
    } catch (e) {
      debugPrint('StoryProvider._cacheStories error: $e');
    }
  }

  Future<void> _cacheMyStories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final toCache = _myStories.take(20).toList();
      final encoded =
          json.encode(toCache.map((story) => story.toJson()).toList());
      await prefs.setString(_myStoriesCacheKey, encoded);
    } catch (e) {
      debugPrint('StoryProvider._cacheMyStories error: $e');
    }
  }

  /// Load all stories from all users (others' stories)
  /// API: GET /api/v2/Story/getAll?page=1&limit=10
  Future<void> loadAllStories({
    int page = 1,
    int limit = 10,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _repository.getAllStories(page: page, limit: limit);

    result.fold(
      (failure) {
        debugPrint('StoryProvider.loadAllStories: Failed - ${failure.message}');
        _error = failure;
        _isLoading = false;
      },
      (response) async {
        debugPrint('StoryProvider.loadAllStories: Success - found ${response.data.length} stories');
        _stories = response.data;
        _isLoading = false;
        await _cacheStories();
      },
    );

    notifyListeners();
  }

  /// Load stories for the authenticated user only
  Future<void> loadMyStories() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _repository.getStoriesByAuth();

    result.fold(
      (failure) {
        debugPrint('StoryProvider.loadMyStories: Failed - ${failure.message}');
        _error = failure;
        _isLoading = false;
      },
      (response) async {
        debugPrint('StoryProvider.loadMyStories: Success - found ${response.data.length} stories');
        _myStories = response.data;
        _isLoading = false;
        await _cacheMyStories();
      },
    );

    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearStories() {
    _stories = [];
    _myStories = [];
    notifyListeners();
  }

  /// Clear all story data. Call on logout so next user gets fresh data.
  void clearCacheOnLogout() {
    _stories = [];
    _myStories = [];
    _error = null;
    notifyListeners();
  }

  /// Delete a story by ID
  Future<void> deleteStory(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _repository.deleteStory(id);

    result.fold(
      (failure) {
        debugPrint('StoryProvider.deleteStory: Failed - ${failure.message}');
        _error = failure;
        _isLoading = false;
      },
      (_) {
        debugPrint('StoryProvider.deleteStory: Success - story deleted');
        // Remove from local lists
        _stories.removeWhere((story) => story.id == id);
        _myStories.removeWhere((story) => story.id == id);
        _isLoading = false;
      },
    );

    notifyListeners();
  }
}
