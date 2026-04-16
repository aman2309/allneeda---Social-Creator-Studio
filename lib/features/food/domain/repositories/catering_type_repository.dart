import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/catering_type.dart';

/// Repository interface for catering types
abstract class CateringTypeRepository {
  Future<Either<Failure, List<CateringType>>> getCateringTypes({
    int page = 1,
    int limit = 10,
  });
}

