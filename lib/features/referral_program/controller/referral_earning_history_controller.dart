import 'package:flutter/foundation.dart';

import '../models/referral_earning_history_model.dart';
import '../repository/referral_repository.dart';

class ReferralEarningHistoryController
    extends ChangeNotifier {
  ReferralEarningHistoryController(
      this._repository,
      );

  final ReferralRepository _repository;

  // =========================================================
  // Constants
  // =========================================================

  static const int pageLimit = 10;

  static const String allTime = 'all_time';
  static const String last30Days = 'last_30_days';
  static const String last3Months = 'last_3_months';

  // =========================================================
  // State
  // =========================================================

  String _selectedPeriod = allTime;

  List<ReferralEarningHistoryModel> _history = [];

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isRefreshing = false;

  String? _errorMessage;

  int _currentPage = 1;
  int _totalPages = 1;
  int _totalItems = 0;

  bool _hasNextPage = false;
  bool _hasPreviousPage = false;

  // Prevent duplicate requests.
  String? _activeRequestKey;

  // =========================================================
  // Getters
  // =========================================================

  String get selectedPeriod => _selectedPeriod;

  List<ReferralEarningHistoryModel> get history =>
      List.unmodifiable(_history);

  bool get isLoading => _isLoading;

  bool get isLoadingMore => _isLoadingMore;

  bool get isRefreshing => _isRefreshing;

  String? get errorMessage => _errorMessage;

  int get currentPage => _currentPage;

  int get totalPages => _totalPages;

  int get totalItems => _totalItems;

  bool get hasNextPage => _hasNextPage;

  bool get hasPreviousPage => _hasPreviousPage;

  bool get hasData => _history.isNotEmpty;

  bool get isEmpty =>
      !_isLoading && _history.isEmpty;

  // =========================================================
  // Initial Load
  // =========================================================

  Future<void> loadHistory({
    bool forceRefresh = false,
  }) async {
    if (_isLoading && !forceRefresh) {
      return;
    }

    if (!forceRefresh &&
        _history.isNotEmpty) {
      return;
    }

    _currentPage = 1;

    await _fetchHistory(
      page: 1,
      isInitialLoad: true,
      replaceData: true,
    );
  }

  // =========================================================
  // Change Period
  // =========================================================

  Future<void> changePeriod(
      String period,
      ) async {
    if (period == _selectedPeriod) {
      return;
    }

    if (!_isValidPeriod(period)) {
      return;
    }

    _selectedPeriod = period;

    _currentPage = 1;
    _totalPages = 1;
    _totalItems = 0;

    _hasNextPage = false;
    _hasPreviousPage = false;

    _history = [];

    _errorMessage = null;

    notifyListeners();

    await _fetchHistory(
      page: 1,
      isInitialLoad: true,
      replaceData: true,
    );
  }

  // =========================================================
  // Refresh
  // =========================================================

  Future<void> refreshHistory() async {
    if (_isRefreshing) {
      return;
    }

    _isRefreshing = true;
    _errorMessage = null;

    notifyListeners();

    try {
      await _fetchHistory(
        page: 1,
        isInitialLoad: false,
        replaceData: true,
        isRefresh: true,
      );
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  // =========================================================
  // Pagination
  // =========================================================

  Future<void> loadNextPage() async {
    if (_isLoading ||
        _isLoadingMore ||
        !_hasNextPage) {
      return;
    }

    final int nextPage =
        _currentPage + 1;

    await _fetchHistory(
      page: nextPage,
      isInitialLoad: false,
      replaceData: false,
      isLoadMore: true,
    );
  }

  // =========================================================
  // API Request
  // =========================================================

  Future<void> _fetchHistory({
    required int page,
    required bool isInitialLoad,
    required bool replaceData,
    bool isLoadMore = false,
    bool isRefresh = false,
  }) async {
    final String requestKey =
        '$_selectedPeriod-$page';

    // Prevent the same request from being
    // fired multiple times simultaneously.
    if (_activeRequestKey == requestKey) {
      return;
    }

    _activeRequestKey = requestKey;

    if (isInitialLoad) {
      _isLoading = true;
    }

    if (isLoadMore) {
      _isLoadingMore = true;
    }

    if (isRefresh) {
      _errorMessage = null;
    }

    notifyListeners();

    try {
      final ReferralEarningHistoryResponse
      response =
      await _repository.getEarningHistory(
        period: _selectedPeriod,
        page: page,
        limit: pageLimit,
      );

      if (!response.success) {
        throw Exception(
          response.message.isNotEmpty
              ? response.message
              : 'Unable to load earning history.',
        );
      }

      // -------------------------------------------------------
      // Replace data
      // -------------------------------------------------------

      if (replaceData) {
        _history = List<
            ReferralEarningHistoryModel>.from(
          response.data,
        );
      }

      // -------------------------------------------------------
      // Append next page
      // -------------------------------------------------------

      else {
        _appendUniqueItems(
          response.data,
        );
      }

      // -------------------------------------------------------
      // Pagination
      // -------------------------------------------------------

      _currentPage =
          response.pagination.currentPage;

      _totalPages =
          response.pagination.totalPages;

      _totalItems =
          response.pagination.totalItems;

      _hasNextPage =
          response.pagination.hasNextPage;

      _hasPreviousPage =
          response.pagination.hasPrevPage;

      _errorMessage = null;
    } catch (e) {
      // Don't destroy already loaded data
      // when pagination fails.
      if (isInitialLoad ||
          replaceData) {
        _errorMessage =
            _cleanErrorMessage(e);
      }
    } finally {
      _isLoading = false;
      _isLoadingMore = false;

      if (_activeRequestKey ==
          requestKey) {
        _activeRequestKey = null;
      }

      notifyListeners();
    }
  }

  // =========================================================
  // Append Without Duplicates
  // =========================================================

  void _appendUniqueItems(
      List<ReferralEarningHistoryModel>
      newItems,
      ) {
    if (newItems.isEmpty) {
      return;
    }

    final existingIds =
    _history
        .map((item) => item.id)
        .where((id) => id.isNotEmpty)
        .toSet();

    for (final item in newItems) {
      if (item.id.isEmpty ||
          !existingIds.contains(item.id)) {
        _history.add(item);

        if (item.id.isNotEmpty) {
          existingIds.add(item.id);
        }
      }
    }
  }

  // =========================================================
  // Period Validation
  // =========================================================

  bool _isValidPeriod(
      String period,
      ) {
    return period == allTime ||
        period == last30Days ||
        period == last3Months;
  }

  // =========================================================
  // Error
  // =========================================================

  String _cleanErrorMessage(
      Object error,
      ) {
    final message =
    error.toString();

    if (message.startsWith(
      'Exception: ',
    )) {
      return message.substring(
        'Exception: '.length,
      );
    }

    return message;
  }

  // =========================================================
  // Dispose
  // =========================================================

  @override
  void dispose() {
    _activeRequestKey = null;
    super.dispose();
  }
}