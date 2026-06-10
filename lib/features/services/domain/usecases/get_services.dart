import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/dashboard_service.dart';
import '../repositories/services_repository.dart';

/// Use case for fetching dashboard services
class GetServices {
  const GetServices(this.repository);

  final ServicesRepository repository;

  Future<Either<Failure, List<DashboardService>>> call() async {
    return repository.getServices();
  }
}


