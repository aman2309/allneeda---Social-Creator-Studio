import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/privacy_policy.dart';
import '../../domain/usecases/get_privacy_policies.dart';

/// Provider for privacy policy content.
class PrivacyPolicyProvider extends ChangeNotifier {
  PrivacyPolicyProvider(this._getPrivacyPolicies);

  final GetPrivacyPolicies _getPrivacyPolicies;

  bool _isLoading = false;
  Failure? _error;
  List<PrivacyPolicy> _privacyPolicies = [];

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  List<PrivacyPolicy> get privacyPolicies => _privacyPolicies;

  /// Load privacy policies
  Future<void> loadPrivacyPolicies({int page = 1, int limit = 10}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getPrivacyPolicies(page: page, limit: limit);

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (policies) {
        _privacyPolicies = policies;
        _isLoading = false;
      },
    );

    notifyListeners();
  }
}
