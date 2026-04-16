import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/influencer_application.dart';

/// Repository interface for influencer operations
abstract class InfluencerRepository {
  /// Create influencer application
  Future<Either<Failure, InfluencerApplicationResponse>> createInfluencer(
    InfluencerApplication application,
  );
}
