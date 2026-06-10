import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/profile_setting.dart';
import '../repositories/profile_setting_repository.dart';

/// Use case for getting profile settings by authenticated user
class GetProfileSettingByAuth {
  const GetProfileSettingByAuth(this.repository);

  final ProfileSettingRepository repository;

  Future<Either<Failure, ProfileSetting>> call() async {
    return await repository.getProfileSettingByAuth();
  }
}

