import '../models/privacy_policy_model.dart';

/// Remote data source interface for privacy policy
abstract class PrivacyPolicyRemoteDataSource {
  Future<List<PrivacyPolicyModel>> getPrivacyPolicies({
    int page = 1,
    int limit = 10,
  });
}

