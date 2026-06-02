import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/influencer_application.dart';
import '../repositories/influencer_repository.dart';

/// Use case for creating an influencer application
class CreateInfluencer {
  CreateInfluencer(this.repository);

  final InfluencerRepository repository;

  Future<Either<Failure, InfluencerApplicationResponse>> call(
    InfluencerApplication application,
  ) async {
    return await repository.createInfluencer(application);
  }
}
