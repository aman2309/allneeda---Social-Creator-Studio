import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/privacy_policy.dart';

/// Repository interface for privacy policy
abstract class PrivacyPolicyRepository {
  Future<Either<Failure, List<PrivacyPolicy>>> getPrivacyPolicies({
    int page = 1,
    int limit = 10,
  });
}

