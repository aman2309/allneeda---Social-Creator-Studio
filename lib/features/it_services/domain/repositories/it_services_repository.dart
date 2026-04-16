import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/it_service.dart';

/// Repository interface for IT services
abstract class ItServicesRepository {
  Future<Either<Failure, List<ItService>>> getItServices();
  Future<Either<Failure, ItService>> getItServiceById(String id);
  Future<Either<Failure, List<ItService>>> getItServicesByCategory(String category);
}

