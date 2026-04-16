import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/dashboard_service.dart';

/// Repository interface for dashboard services
abstract class ServicesRepository {
  Future<Either<Failure, List<DashboardService>>> getServices();
}


