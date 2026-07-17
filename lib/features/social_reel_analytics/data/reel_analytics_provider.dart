import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/features/social_reel_analytics/data/reel_analytics_service.dart';
import 'package:mr_amani_customer_app/features/social_reel_analytics/models/reel_analytics_model.dart';


class ReelAnalyticsProvider extends ChangeNotifier {
  ReelAnalyticsProvider();

  final ReelAnalyticsService _service = ReelAnalyticsService();

  /// -------------------------
  /// State
  /// -------------------------

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  ReelAnalyticsModel? _analytics;
  ReelAnalyticsModel? get analytics => _analytics;

  int _selectedPeriod = 7;
  int get selectedPeriod => _selectedPeriod;

  int? _currentPostId;

  /// Tabs
  final List<int> periods = const [
    7,
    15,
    30,
    60,
    90,
    365,
  ];

  /// -------------------------
  /// Fetch Analytics
  /// -------------------------

  Future<void> fetchAnalytics({
    required int realPostId,
    int? period,
    bool showLoader = true,
  }) async {
    try {
      _currentPostId = realPostId;

      if (period != null) {
        _selectedPeriod = period;
      }

      if (showLoader) {
        _isLoading = true;
      }

      _error = null;

      notifyListeners();

      debugPrint("");
      debugPrint("======================================");
      debugPrint("FETCH REEL ANALYTICS");
      debugPrint("Post Id : $realPostId");
      debugPrint("Period  : $_selectedPeriod");
      debugPrint("======================================");

      _analytics = await _service.getAnalytics(
        realPostId: realPostId,
        period: _selectedPeriod,
      );

      debugPrint("Analytics Loaded Successfully");

      debugPrint(
          "Views : ${_analytics?.data?.stats.views.count}");

      debugPrint(
          "Likes : ${_analytics?.data?.stats.likes.count}");

      debugPrint(
          "Comments : ${_analytics?.data?.stats.comments.count}");

      debugPrint(
          "Shares : ${_analytics?.data?.stats.shares.count}");

      debugPrint(
          "Saved : ${_analytics?.data?.stats.saved.count}");

      debugPrint(
          "Insights : ${_analytics?.data?.viewsInsights.length}");

    } catch (e) {
      _error = e.toString();

      debugPrint("");
      debugPrint("========== ANALYTICS ERROR ==========");
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// -------------------------
  /// Tab Click
  /// -------------------------

  Future<void> changePeriod(int period) async {
    if (_selectedPeriod == period) return;

    if (_currentPostId == null) return;

    debugPrint("");
    debugPrint("TAB CLICKED");

    debugPrint("OLD : $_selectedPeriod");

    debugPrint("NEW : $period");

    _selectedPeriod = period;

    notifyListeners();

    await fetchAnalytics(
      realPostId: _currentPostId!,
      period: period,
      showLoader: false,
    );
  }

  /// -------------------------
  /// Refresh
  /// -------------------------

  Future<void> refresh() async {
    if (_currentPostId == null) return;

    await fetchAnalytics(
      realPostId: _currentPostId!,
      period: _selectedPeriod,
    );
  }

  /// -------------------------
  /// Helpers
  /// -------------------------

  bool get hasData => _analytics != null;

  bool get hasError => _error != null;

  ReelAnalyticsData? get data => _analytics?.data;

  ReelStats? get stats => _analytics?.data?.stats;

  List<ViewInsight> get insights =>
      _analytics?.data?.viewsInsights ?? [];
}