import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../entities/update_location_response.dart';
import '../repositories/auth_repository.dart';

/// Use case for updating user location
class UpdateLocation {
  UpdateLocation(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, UpdateLocationResponse>> call(
    UpdateLocationParams params,
  ) async {
    return _repository.updateLocation(params.coordinates);
  }
}

/// Parameters for UpdateLocation use case
class UpdateLocationParams extends Equatable {
  const UpdateLocationParams({
    required this.coordinates,
  });

  final List<double> coordinates;

  @override
  List<Object> get props => [coordinates];
}

