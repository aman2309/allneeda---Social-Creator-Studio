import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/features/onboarding/data/datasources/interest_remote_data_source.dart';
import 'package:mr_amani_customer_app/features/onboarding/data/models/interest_model.dart';
import 'package:mr_amani_customer_app/features/onboarding/data/onboarding_interest_storage.dart';

/// Provider for the interest-selection onboarding step
class InterestSelectionProvider extends ChangeNotifier {
  InterestSelectionProvider(this._dataSource);

  final InterestRemoteDataSource _dataSource;

  final Set<int> _selectedIds = {};
  List<InterestModel> _interests = [];
  bool _loading = true;

  Set<int> get selectedIds => Set.unmodifiable(_selectedIds);
  List<InterestModel> get interests => List.unmodifiable(_interests);
  bool get loading => _loading;

  /// Whether the interest-selection step has already been shown on this device
  Future<bool> checkIfAlreadyShown() =>
      OnboardingInterestStorage.isInterestShown();

  /// Load interests from API
  Future<void> loadInterests() async {
    try {
      _interests = await _dataSource.getAllInterests();
    } catch (e) {
      // Preserve legacy behavior: fail silently, keep list empty
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void toggle(int id) {
    if (_selectedIds.contains(id)) {
      _selectedIds.remove(id);
    } else {
      _selectedIds.add(id);
    }
    notifyListeners();
  }

  /// Mark the step as shown without saving a selection (Skip)
  Future<void> skip() => OnboardingInterestStorage.markInterestShown();

  /// Save the selected interests and mark the step as shown (Let's start)
  Future<void> confirmSelection() {
    return OnboardingInterestStorage.saveInterests(
      _selectedIds.map((e) => e.toString()).toList(),
    );
  }
}
