import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/about_app.dart';

/// Repository interface for About App
abstract class AboutAppRepository {
  Future<Either<Failure, List<AboutApp>>> getAboutApps({
    int page = 1,
    int limit = 10,
  });
}

