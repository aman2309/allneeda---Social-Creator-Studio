import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/error/failures.dart';
import '../data/search_repository.dart';
import '../models/paginated_response.dart';
import '../models/recent_search_item.dart';
import '../models/search_result_item.dart';

class SearchProvider extends ChangeNotifier {
  final SearchRepository _repository;

  SearchProvider(this._repository);

  final TextEditingController searchController = TextEditingController();
  Timer? _debounceTimer;

  String _activeType = 'all';
  String get activeType => _activeType;

  // Recent Searches
  List<RecentSearchItem> _recentSearches = [];
  List<RecentSearchItem> get recentSearches => _recentSearches;
  bool _isLoadingRecent = false;
  bool get isLoadingRecent => _isLoadingRecent;

  // Suggestions
  List<VideoResult> _suggestions = [];
  List<VideoResult> get suggestions => _suggestions;
  bool _isLoadingSuggestions = false;
  bool get isLoadingSuggestions => _isLoadingSuggestions;

  // Search Results (Type: All)
  SearchAllResult? _allResults;
  SearchAllResult? get allResults => _allResults;
  String? _allResultsQuery;

  // Search Results (Single Type)
  final Map<String, List<SearchResultItem>> _typeItems = {};
  final Map<String, Pagination?> _typePagination = {};
  final Map<String, bool> _typeIsLoading = {};
  final Map<String, bool> _typeIsLoadingMore = {};
  final Map<String, String?> _typeError = {};
  final Map<String, String> _typeLastQuery = {};

  bool get isLoading => _activeType == 'all'
      ? (_typeIsLoading['all'] ?? false)
      : (_typeIsLoading[_activeType] ?? false);

  bool get isLoadingMore => _typeIsLoadingMore[_activeType] ?? false;
  String? get errorMessage => _typeError[_activeType];

  List<SearchResultItem> get currentTypeItems => _typeItems[_activeType] ?? [];
  bool get hasNextPage => _typePagination[_activeType]?.hasNextPage ?? false;

  void setActiveType(String type) {
    if (_activeType == type) return;
    _activeType = type;
    notifyListeners();

    final query = searchController.text.trim();
    if (query.isNotEmpty) {
      if (type == 'all') {
        if (_allResultsQuery != query) {
          _performSearch(query, type: 'all');
        }
      } else {
        if (_typeLastQuery[type] != query) {
          _performSearch(query, type: type);
        }
      }
    }
  }

  void onSearchChanged(String value) {
    _debounceTimer?.cancel();
    if (value.isEmpty) {
      _allResults = null;
      _allResultsQuery = null;
      _typeItems.clear();
      _typePagination.clear();
      _typeLastQuery.clear();
      notifyListeners();
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _performSearch(value.trim(), type: _activeType);
    });
  }

  Future<void> _performSearch(String query, {required String type}) async {
    if (query.isEmpty) return;

    // Skip if this exact query for this type is already loaded successfully
    // (prevents duplicate API calls from repeated submits / tab switches).
    final lastQuery = type == 'all' ? _allResultsQuery : _typeLastQuery[type];
    final hasCachedResults = type == 'all'
        ? _allResults != null
        : (_typeItems[type]?.isNotEmpty ?? false);
    if (lastQuery == query && hasCachedResults && _typeError[type] == null) {
      return;
    }

    _typeIsLoading[type] = true;
    _typeError[type] = null;

    // Defer notification to avoid "setState() or markNeedsBuild() called during build" errors
    // if this is triggered during a build or transition.
    scheduleMicrotask(() => notifyListeners());

    if (type == 'all') {
      final result = await _repository.searchAll(query);
      result.fold((failure) => _typeError['all'] = failure.message, (data) {
        _allResults = data;
        _allResultsQuery = query;
        _typeItems['all'] = [];
      });
    } else {
      final result = await _repository.searchType(q: query, type: type);
      result.fold((failure) => _typeError[type] = failure.message, (data) {
        _typeItems[type] = data.value1;
        _typePagination[type] = data.value2;
        _typeLastQuery[type] = query;
      });
    }

    _typeIsLoading[type] = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    final query = searchController.text.trim();
    if (query.isEmpty || _activeType == 'all' || !hasNextPage || isLoadingMore)
      return;

    final currentPage = _typePagination[_activeType]?.currentPage ?? 1;

    _typeIsLoadingMore[_activeType] = true;
    notifyListeners();

    final result = await _repository.searchType(
      q: query,
      type: _activeType,
      page: currentPage + 1,
    );

    result.fold((failure) => _typeError[_activeType] = failure.message, (data) {
      _typeItems[_activeType] = [
        ...(_typeItems[_activeType] ?? []),
        ...data.value1,
      ];
      _typePagination[_activeType] = data.value2;
    });

    _typeIsLoadingMore[_activeType] = false;
    notifyListeners();
  }

  Future<void> initSearch() async {
    fetchRecentSearches();
    fetchSuggestions();
  }

  Future<void> fetchRecentSearches() async {
    _isLoadingRecent = true;
    notifyListeners();

    final result = await _repository.getRecentSearches(limit: 5);
    result.fold((failure) {
      if (failure is AuthFailure) {
        _recentSearches = [];
      }
    }, (data) => _recentSearches = data);

    _isLoadingRecent = false;
    notifyListeners();
  }

  Future<void> fetchSuggestions({bool refresh = false}) async {
    if (refresh) {
      _suggestions = [];
    }

    if (_suggestions.isNotEmpty && !refresh) return;

    _isLoadingSuggestions = true;
    notifyListeners();

    final result = await _repository.getSuggestions(page: 1);
    result.fold((failure) {}, (data) {
      _suggestions = data.value1;
    });

    _isLoadingSuggestions = false;
    notifyListeners();
  }

  Future<void> submitSearch(String keyword) async {
    searchController.text = keyword;
    searchController.selection = TextSelection.collapsed(
      offset: keyword.length,
    );
    onSearchChanged(keyword);

    // Save to recent
    _repository.saveRecentSearch(keyword: keyword, searchType: _activeType);
    fetchRecentSearches();
  }

  Future<void> deleteRecent(int id) async {
    await _repository.deleteRecentSearch(id);
    _recentSearches.removeWhere((item) => item.searchId == id);
    notifyListeners();
  }

  Future<void> clearRecent() async {
    await _repository.clearRecentSearches();
    _recentSearches.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }
}
