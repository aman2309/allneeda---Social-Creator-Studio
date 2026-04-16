import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/catering_type.dart';
import '../repositories/catering_type_repository.dart';

/// Use case for getting catering types
class GetCateringTypes {
  GetCateringTypes(this._repository);

  final CateringTypeRepository _repository;

  Future<Either<Failure, List<CateringType>>> call({
    int page = 1,
    int limit = 10,
  }) async {
    return await _repository.getCateringTypes(
      page: page,
      limit: limit,
    );
  }
}

