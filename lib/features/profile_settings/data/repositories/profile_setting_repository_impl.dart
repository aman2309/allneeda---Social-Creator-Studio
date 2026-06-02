import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/profile_setting.dart';
import '../../domain/repositories/profile_setting_repository.dart';
import '../datasources/profile_setting_remote_data_source.dart';
import '../models/profile_setting_model.dart';
import '../models/notification_setting_model.dart';

/// Profile setting repository implementation
class ProfileSettingRepositoryImpl implements ProfileSettingRepository {
  ProfileSettingRepositoryImpl(
    this._remoteDataSource,
    this._networkInfo,
  );

  final ProfileSettingRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  @override
  Future<Either<Failure, ProfileSetting>> getProfileSettingByAuth() async {
    if (await _networkInfo.isConnected) {
      try {
        final result = await _remoteDataSource.getProfileSettingByAuth();
        return Right(result);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(
          message: e.message,
          statusCode: e.statusCode,
        ));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(const NetworkFailure(
        message: 'No internet connection',
      ));
    }
  }

  @override
  Future<Either<Failure, ProfileSetting>> createProfileSetting(
    ProfileSetting profileSetting,
  ) async {
    if (await _networkInfo.isConnected) {
      try {
        final model = ProfileSettingModel(
          userId: profileSetting.userId,
          smsAlerts: profileSetting.smsAlerts,
          appTheme: profileSetting.appTheme,
          termsCondition: profileSetting.termsCondition,
          privacyPolicy: profileSetting.privacyPolicy,
          notifications: profileSetting.notifications
              .map((n) => NotificationSettingModel(
                    type: n.type,
                    status: n.status,
                  ))
              .toList(),
        );
        final result = await _remoteDataSource.createProfileSetting(model);
        return Right(result);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(
          message: e.message,
          statusCode: e.statusCode,
        ));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(const NetworkFailure(
        message: 'No internet connection',
      ));
    }
  }

  @override
  Future<Either<Failure, ProfileSetting>> updateProfileSetting(
    int userId,
    ProfileSetting profileSetting,
  ) async {
    if (await _networkInfo.isConnected) {
      try {
        final model = ProfileSettingModel(
          userId: profileSetting.userId,
          smsAlerts: profileSetting.smsAlerts,
          appTheme: profileSetting.appTheme,
          termsCondition: profileSetting.termsCondition,
          privacyPolicy: profileSetting.privacyPolicy,
          notifications: profileSetting.notifications
              .map((n) => NotificationSettingModel(
                    type: n.type,
                    status: n.status,
                  ))
              .toList(),
        );
        final result =
            await _remoteDataSource.updateProfileSetting(userId, model);
        return Right(result);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(
          message: e.message,
          statusCode: e.statusCode,
        ));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(const NetworkFailure(
        message: 'No internet connection',
      ));
    }
  }
}

