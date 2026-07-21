import 'package:flutter/material.dart';
import 'package:mr_amani_customer_app/core/network/api_client.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/features/onboarding/presentation/models/onboarding_slider_model.dart';

/// Provider for onboarding state management
class OnboardingProvider extends ChangeNotifier {
  final PageController pageController = PageController();

  List<OnboardingSliderModel> _sliders = [];
  bool _isLoading = true;
  String? _error;

  int _currentPage = 0;

  List<OnboardingSliderModel> get sliders => _sliders;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get totalPages => _sliders.length;

  /// Check if current page is the last page
  bool get isLastPage => totalPages > 0 && _currentPage == totalPages - 1;

  /// Load sliders from API
  Future<void> loadSliders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiClient.instance.get(ApiEndpoints.getAllSliders);
      final data = response.data as Map<String, dynamic>?;
      final list = data?['data'] as List<dynamic>?;

      if (list != null) {
        _sliders = list
            .whereType<Map<String, dynamic>>()
            .map(OnboardingSliderModel.fromJson)
            .where((s) => s.status && s.image.isNotEmpty)
            .toList();
      } else {
        _sliders = [];
      }
    } catch (e) {
      _error = e.toString();
      _sliders = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Navigate to next page
  void nextPage() {
    if (_currentPage < totalPages - 1) {
      _currentPage++;
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      notifyListeners();
    }
  }

  /// Navigate to previous page
  void previousPage() {
    if (_currentPage > 0) {
      _currentPage--;
      pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      notifyListeners();
    }
  }

  /// Update current page index
  void updatePage(int index) {
    if (index != _currentPage && index >= 0 && index < totalPages) {
      _currentPage = index;
      notifyListeners();
    }
  }

  /// Skip onboarding
  void skip() {
    if (totalPages > 0) {
      _currentPage = totalPages - 1;
      pageController.jumpToPage(totalPages - 1);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
}
