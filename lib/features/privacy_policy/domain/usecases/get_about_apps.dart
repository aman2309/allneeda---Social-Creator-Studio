import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/about_app.dart';
import '../repositories/about_app_repository.dart';

/// Use case for getting About App information
class GetAboutApps {
  const GetAboutApps(this.repository);

  final AboutAppRepository repository;

  Future<Either<Failure, List<AboutApp>>> call({
    int page = 1,
    int limit = 10,
  }) async {
    return await repository.getAboutApps(page: page, limit: limit);
  }
}

