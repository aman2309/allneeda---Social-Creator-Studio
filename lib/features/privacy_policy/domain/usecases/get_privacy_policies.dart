import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/privacy_policy.dart';
import '../repositories/privacy_policy_repository.dart';

/// Use case for getting privacy policies
class GetPrivacyPolicies {
  const GetPrivacyPolicies(this.repository);

  final PrivacyPolicyRepository repository;

  Future<Either<Failure, List<PrivacyPolicy>>> call({
    int page = 1,
    int limit = 10,
  }) async {
    return await repository.getPrivacyPolicies(page: page, limit: limit);
  }
}

