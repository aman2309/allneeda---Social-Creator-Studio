import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/it_service.dart';
import '../repositories/it_services_repository.dart';

/// Use case for getting all IT services
class GetItServices {
  const GetItServices(this.repository);

  final ItServicesRepository repository;

  Future<Either<Failure, List<ItService>>> call() async {
    return await repository.getItServices();
  }
}

